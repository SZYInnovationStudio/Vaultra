// Aliases are matched locally. Only values from this allowlist can form
// asset paths. The title is the issuer, or the account when issuer is empty.
const _aliases = <String, List<String>>{
  '1password': ['1password.com'],
  'aws': ['aws.amazon.com', 'amazonaws.com', 'amazonwebservices'],
  'adobe': ['adobe.com', 'adobeid'],
  'alibabacloud': ['aliyun', 'aliyun.com', 'alibabacloud.com', '阿里云'],
  'amazon': ['amazon.com', 'amazon.co.jp', 'amazon.co.uk', '亚马逊'],
  'atlassian': ['atlassian.com', 'jira', 'confluence'],
  'binance': ['binance.com', 'binance.us', 'binanceus', '币安'],
  'bitbucket': ['bitbucket.org'],
  'bitwarden': ['bitwarden.com', 'bitwarden.eu'],
  'bybit': ['bybit.com'],
  'canva': ['canva.com'],
  'cloudflare': ['cloudflare.com'],
  'coinbase': ['coinbase.com'],
  'digitalocean': ['digitalocean.com'],
  'discord': ['discord.com', 'discordapp.com'],
  'docker': ['docker.com', 'dockerhub'],
  'dropbox': ['dropbox.com'],
  'ea': ['ea.com', 'electronicarts'],
  'epicgames': ['epicgames.com', 'epic'],
  'facebook': ['facebook.com'],
  'fastmail': ['fastmail.com'],
  'figma': ['figma.com'],
  'github': ['github.com', 'githubenterprise'],
  'gitlab': ['gitlab.com'],
  'godaddy': ['godaddy.com'],
  'google': [
    'google.com',
    'gmail',
    'gmail.com',
    'googlemail.com',
    'googleaccount',
    '谷歌',
    '谷歌账号',
    'google.com.hk',
    'google.com.tw',
  ],
  'heroku': ['heroku.com'],
  'hetzner': ['hetzner.com'],
  'huawei': ['huawei.com', '华为', '华为账号'],
  'huggingface': ['huggingface.co'],
  'instagram': ['instagram.com'],
  'jetbrains': ['jetbrains.com', 'jetbrainsaccount'],
  'kraken': ['kraken.com'],
  'lastpass': ['lastpass.com'],
  'linkedin': ['linkedin.com', '领英'],
  'linode': ['linode.com'],
  'mega': ['mega.nz', 'mega.io'],
  'microsoftazure': ['azure.com', 'microsoftentraid', 'azure'],
  'microsoft': [
    'microsoft.com',
    'microsoftaccount',
    'live.com',
    '微软',
    '微软账户',
    'microsoftonline.com',
  ],
  'namecheap': ['namecheap.com'],
  'netlify': ['netlify.com'],
  'nextcloud': ['nextcloud.com'],
  'nintendo': ['nintendo.com', 'nintendoaccount', '任天堂'],
  'notion': ['notion.so', 'notion.com'],
  'okx': ['okx.com', '欧易'],
  'openai': ['chatgpt', 'openai.com', 'chatgpt.com'],
  'oraclecloud': ['oracle.com', 'oracle'],
  'outlook': ['outlook.com', 'hotmail.com', 'hotmail'],
  'patreon': ['patreon.com'],
  'paypal': ['paypal.com', '贝宝'],
  'playstation': ['playstation.com', 'psn'],
  'proton': [
    'proton.me',
    'protonmail',
    'protonmail.com',
    'protonvpn',
    'protonvpn.com',
  ],
  'pypi': ['pypi.org'],
  'reddit': ['reddit.com'],
  'roblox': ['roblox.com'],
  'rockstargames': ['rockstargames.com', 'rockstar'],
  'samsungaccount': ['samsung.com', 'samsung', '三星'],
  'shopify': ['shopify.com'],
  'slack': ['slack.com'],
  'spotify': ['spotify.com'],
  'steam': ['steamcommunity.com', 'steampowered.com', 'steamguard'],
  'stripe': ['stripe.com'],
  'synology': ['synology.com', 'synologydsm', 'synologyaccount', '群晖'],
  'teamviewer': ['teamviewer.com'],
  'tencentcloud': ['cloud.tencent.com', '腾讯云'],
  'tiktok': ['tiktok.com'],
  'tuta': ['tuta.com', 'tutanota', 'tutanota.com'],
  'twitch': ['twitch.tv'],
  'ubisoft': ['ubisoft.com', 'uplay'],
  'vercel': ['vercel.com'],
  'wordpress': ['wordpress.com', 'wordpress.org'],
  'x': ['twitter', 'twitter.com', 'x.com'],
  'yahoo': ['yahoo.com'],
  'zoho': ['zoho.com'],
  'zoom': ['zoom.us', 'zoom.com'],
  'ebay': ['ebay.com'],
  'npm': ['npmjs.com'],
};

const _dark = {
  '1password',
  'amazon',
  'aws',
  'bitwarden',
  'bybit',
  'dropbox',
  'epicgames',
  'fastmail',
  'github',
  'hetzner',
  'kraken',
  'lastpass',
  'notion',
  'okx',
  'patreon',
  'playstation',
  'roblox',
  'synology',
  'teamviewer',
  'tiktok',
  'ubisoft',
  'vercel',
  'wordpress',
  'x',
};

final _names = <String, String>{
  for (final service in _aliases.entries) ...{
    service.key: service.key,
    for (final alias in service.value) alias: service.key,
  },
};

final _spaces = RegExp(r'[\s+_-]+');
final _labelSeparator = RegExp(r'[:：（(]');
final _host = RegExp(r'^(?:[a-z0-9-]+\.)+[a-z0-9-]+$');

String? _match(String title) {
  var name = title.trim().toLowerCase();
  if (name.isEmpty) return null;
  if (name.startsWith('https://') || name.startsWith('http://')) {
    final url = Uri.tryParse(name);
    if (url == null || url.userInfo.isNotEmpty) return null;
    name = url.host;
  } else {
    // Accept "GitHub: alice" and "GitHub (Work)" but don't infer the
    // service from the provider of a sign-in email address.
    final split = name.indexOf(_labelSeparator);
    if (split >= 0) name = name.substring(0, split).trimRight();
    if (name.contains('@')) return null;
    if (name.endsWith('/')) name = name.substring(0, name.length - 1);
  }
  if (!name.contains('.')) return _names[name.replaceAll(_spaces, '')];
  if (!_host.hasMatch(name)) return null;
  // Prefer the most specific known domain (aws.amazon.com before amazon.com).
  while (name.contains('.')) {
    final match = _names[name];
    if (match != null) return match;
    name = name.substring(name.indexOf('.') + 1);
  }
  return null;
}

String? serviceIconFor(String title, {required bool dark}) {
  final id = _match(title);
  if (id == null) return null;
  final suffix = dark && _dark.contains(id) ? '_dark' : '';
  return 'assets/services/$id$suffix.png';
}
