part of 'settings_page.dart';

class AboutSettings extends StatefulWidget {
  const AboutSettings({super.key});

  @override
  State<AboutSettings> createState() => _AboutSettingsState();
}

class _AboutSettingsState extends State<AboutSettings> {
  bool isCheckingUpdate = false;

  @override
  Widget build(BuildContext context) {
    return SmoothCustomScrollView(
      slivers: [
        SliverAppbar(title: Text("About".tl)),
        SizedBox(
          height: 112,
          width: double.infinity,
          child: Center(
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(136),
              ),
              clipBehavior: Clip.antiAlias,
              child: const Image(
                image: AssetImage("assets/app_icon.png"),
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ).paddingTop(16).toSliver(),
        Column(
          children: [
            const SizedBox(height: 8),
            Text(
              "V${App.version}",
              style: const TextStyle(fontSize: 16),
            ),
            Text(appBrandName),
            Text("Novvera is a free and open-source light novel reader.".tl),
            const SizedBox(height: 8),
          ],
        ).toSliver(),
        ListTile(
          title: Text("Check for updates".tl),
          trailing: Button.filled(
            isLoading: isCheckingUpdate,
            child: Text("Check".tl),
            onPressed: () {
              setState(() {
                isCheckingUpdate = true;
              });
              checkUpdateUi().whenComplete(() {
                if (mounted) {
                  setState(() {
                    isCheckingUpdate = false;
                  });
                }
              });
            },
          ).fixHeight(32),
        ).toSliver(),
        _SwitchSetting(
          title: "Check for updates on startup".tl,
          settingKey: "checkUpdateOnStart",
        ).toSliver(),
        _SwitchSetting(
          title: "Auto download updates".tl,
          settingKey: "tryAutoUpdate",
        ).toSliver(),
        ListTile(
          title: Text("Github".tl),
          trailing: const Icon(Icons.open_in_new),
          onTap: () {
            launchUrlString(appRepoUrl);
          },
        ).toSliver(),
        ListTile(
          title: Text("QQ Group".tl),
          trailing: const Icon(Icons.open_in_new),
          onTap: () {
            launchUrlString(appQqGroupUrl);
          },
        ).toSliver(),
        _AboutSection(title: "Developers".tl, people: aboutDevelopers)
            .toSliver(),
        _AboutSection(title: "Credits".tl, people: aboutCredits).toSliver(),
        const SizedBox(height: 32).toSliver(),
      ],
    );
  }
}

/// 开发人员 / 致谢区块：头像 + 名字 + 职责说明。
class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.title, required this.people});

  final String title;
  final List<AboutPerson> people;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        for (final p in people) _AboutPersonTile(person: p),
      ],
    );
  }
}

class _AboutPersonTile extends StatelessWidget {
  const _AboutPersonTile({required this.person});

  final AboutPerson person;

  @override
  Widget build(BuildContext context) {
    final tile = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              person.avatar,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      person.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        person.role.tl,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    if (person.url != null) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  person.description.tl,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
    );
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: tile,
    );
    if (person.url == null) return content;
    return InkWell(
      onTap: () => launchUrlString(person.url!),
      child: content,
    );
  }
}
