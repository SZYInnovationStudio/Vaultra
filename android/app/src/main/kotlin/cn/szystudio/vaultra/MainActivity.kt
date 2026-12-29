package cn.szystudio.vaultra

import android.app.Activity
import android.app.WallpaperManager
import android.os.Build
import android.util.Xml
import org.xmlpull.v1.XmlPullParser
import java.io.File
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.DocumentsContract
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterFragmentActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private var pending: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
    }

    private fun io(result: MethodChannel.Result, task: () -> Any?) {
        worker.execute {
            try {
                val data = task()
                runOnUiThread { result.success(data) }
            } catch (_: Exception) {
                runOnUiThread { result.error("file", null, null) }
            }
        }
    }

    private fun systemFonts(): List<String> {
        val names = mutableSetOf("sans-serif", "serif", "monospace", "sans-serif-condensed")
        runCatching {
            File("/system/etc/fonts.xml").inputStream().use { input ->
                val parser = Xml.newPullParser()
                parser.setInput(input, "UTF-8")
                while (parser.next() != XmlPullParser.END_DOCUMENT) {
                    if (parser.eventType == XmlPullParser.START_TAG &&
                        (parser.name == "family" || parser.name == "alias")) {
                        parser.getAttributeValue(null, "name")?.let { names.add(it) }
                    }
                }
            }
        }
        return names.sorted()
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "cn.szystudio.vaultra/files")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "installUpdate" -> {
                        try {
                            val file = File(call.arguments as String).canonicalFile
                            val dir = File(cacheDir, "vaultra-updates").canonicalFile
                            require(file.isFile && file.parentFile == dir && file.extension == "apk")
                            if (!packageManager.canRequestPackageInstalls()) {
                                startActivity(Intent(android.provider.Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    Uri.parse("package:$packageName")))
                                result.success(false)
                            } else {
                                val apk = androidx.core.content.FileProvider.getUriForFile(
                                    this, "$packageName.updates", file)
                                startActivity(Intent(Intent.ACTION_VIEW).apply {
                                    setDataAndType(apk, "application/vnd.android.package-archive")
                                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                })
                                result.success(true)
                            }
                        } catch (_: Exception) {
                            result.error("install", null, null)
                        }
                    }
                    "fonts" -> io(result) { systemFonts() }
                    "wallpaper" -> io(result) {
                        if (Build.VERSION.SDK_INT >= 27) {
                            WallpaperManager.getInstance(this)
                                .getWallpaperColors(WallpaperManager.FLAG_SYSTEM)
                                ?.primaryColor?.toArgb()?.toLong()?.and(0xffffffffL)
                        } else null
                    }
                    "secure" -> {
                        val flag = WindowManager.LayoutParams.FLAG_SECURE
                        if (call.arguments == true) window.addFlags(flag) else window.clearFlags(flag)
                        result.success(null)
                    }
                    "directory", "pick" -> {
                        if (pending != null) {
                            result.error("busy", null, null)
                            return@setMethodCallHandler
                        }
                        val tree = call.method == "directory"
                        val intent = if (tree) Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                            addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
                        } else Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = if (call.arguments == true) "image/*" else "*/*"
                        }
                        intent.putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                        try {
                            pending = result
                            startActivityForResult(intent, if (tree) 901 else 902)
                        } catch (_: Exception) {
                            pending = null
                            result.error("file", null, null)
                        }
                    }
                    "write" -> io(result) {
                        val args = call.arguments as List<*>
                        val tree = Uri.parse(args[0] as String)
                        val parent = DocumentsContract.buildDocumentUriUsingTree(
                            tree, DocumentsContract.getTreeDocumentId(tree))
                        val doc = DocumentsContract.createDocument(contentResolver, parent,
                            "application/octet-stream", args[1] as String) ?: error("create")
                        try {
                            requireNotNull(contentResolver.openOutputStream(doc)).use {
                                it.write(args[2] as ByteArray)
                                it.flush()
                            }
                        } catch (e: Exception) {
                            DocumentsContract.deleteDocument(contentResolver, doc)
                            throw e
                        }
                        null
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Flutter activity result bridge")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 901 && requestCode != 902) return
        val result = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        io(result) {
            if (requestCode == 901) {
                contentResolver.takePersistableUriPermission(uri,
                    Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
                uri.toString()
            } else {
                requireNotNull(contentResolver.openInputStream(uri)).use { input ->
                    val buffer = ByteArray(16384)
                    val out = java.io.ByteArrayOutputStream()
                    while (true) {
                        val n = input.read(buffer)
                        if (n < 0) break
                        require(out.size() + n <= 16 * 1024 * 1024)
                        out.write(buffer, 0, n)
                    }
                    out.toByteArray()
                }
            }
        }
    }

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }
}
