import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../auth/providers/auth_provider.dart';
import '../home/providers/home_provider.dart';
import '../team/team_detail_screen.dart';
import 'marketplace.dart';
import 'providers/marketplace_provider.dart';
import 'widgets/marketplace_filters.dart';
import 'widgets/playground_browse_chrome.dart';
import 'widgets/playground_player_card.dart';
import 'widgets/playground_team_card.dart';

class JoinTeamListScreen extends StatelessWidget {
  const JoinTeamListScreen({
    super.key,
    this.findPlayers = false,
    this.initialSport,
    this.initialTeam,
  });
  final bool findPlayers;
  final int? initialSport;
  final int? initialTeam;
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => context.read<MarketplaceProvider>().forRoute(
      players: findPlayers,
      initialSport: initialSport,
      initialTeam: initialTeam,
      user: profileUserId(fields(context.read<AuthProvider>().checkResponse)),
    ),
    child: const _MarketplaceView(),
  );
}

class _MarketplaceView extends StatefulWidget {
  const _MarketplaceView();
  @override
  State<_MarketplaceView> createState() => _MarketplaceViewState();
}

class _MarketplaceViewState extends State<_MarketplaceView> {
  late final model = context.read<MarketplaceProvider>();
  final search = TextEditingController();
  final scroll = ScrollController();
  final joining = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) model.refresh();
    });
    scroll.addListener(() {
      if (scroll.position.extentAfter <= 200 &&
          model.results.error == null &&
          model.results.items.isNotEmpty) {
        model.fetch();
      }
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    search.dispose();
    super.dispose();
  }

  void switchMode() {
    search.clear();

    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> invite(int player) async {
    try {
      final sent = await model.sendInvite(player);
      if (mounted && sent) notify('Invitation sent.');
    } catch (e) {
      if (mounted) notify(model.message(e));
    }
  }

  Future<void> join(RowData row) async {
    final id = positiveId(row['id']);
    if (id == null || !joining.add(id)) return;
    setState(() {});
    final provider = context.read<HomeProvider>();
    final res = await provider.joinTeamRequest(id);
    if (!mounted) return;
    setState(() => joining.remove(id));
    if (res?['success'] == true) {
      notify('Join request sent. Waiting for captain approval.');
      if (!model.players && !model.loading) model.resetResults();
    } else {
      notify(apiError(res ?? {}, 'Could not send join request.'));
    }
  }

  Future<void> editFilters() async {
    final next = await showModalBottomSheet<BrowseFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xff191e2a),
      builder: (_) =>
          MarketplaceFilters(players: model.players, initial: model.filters),
    );
    if (!mounted || next == null) return;
    model.applyFilters(next);
  }

  Widget retry(String error, VoidCallback action) => Row(
    children: [
      Expanded(
        child: Text(
          error,
          style: const TextStyle(color: AppColors.amberAccent),
        ),
      ),
      TextButton(
        onPressed: action,
        child: const Text('Retry', style: TextStyle(color: playgroundLime)),
      ),
    ],
  );

  Widget availabilityCard(Sport selected) {
    final id = selected.id;
    final setting = model.availability.value(id);
    final busy = model.availability.loading || model.availability.saving(id);
    final error = model.availability.error(id);
    final enabled =
        !busy && setting != null && model.availability.loadError == null;
    return Column(
      children: [
        ReadyToPlayBanner(
          enabled: setting?.available,
          busy: busy,
          sport: selected.name,
          onChanged: enabled ? (v) => model.updateAvailability(id, v) : null,
        ),
        if (error != null) retry(error, model.refreshAvailability),
        if (setting != null &&
            (selected.roles.isNotEmpty ||
                setting.roleId != null ||
                setting.roleName != null))
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('My position', style: TextStyle(color: Colors.white)),
              Flexible(
                child: PopupMenuButton<int>(
                  enabled: enabled,
                  position: PopupMenuPosition.under,
                  color: const Color(0xff191e2a),
                  surfaceTintColor: Colors.transparent,
                  onSelected: (v) => model.updateAvailability(
                    id,
                    setting.available,
                    changeRole: true,
                    roleId: v == 0 ? null : v,
                  ),
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 0,
                      child: Text(
                        'No position',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    for (final entry in selected.roles.entries)
                      PopupMenuItem(
                        value: entry.key,
                        child: Text(
                          entry.value,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 12,
                      top: 12,
                      bottom: 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            selected.roles[setting.roleId] ??
                                setting.roleName ??
                                (setting.roleId == null
                                    ? 'No position'
                                    : 'Inactive position'),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const Icon(Icons.expand_more, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget teamSelector() {
    if (model.gettingTeams) {
      return const LinearProgressIndicator(color: playgroundLime);
    }
    if (model.teamError != null) {
      return retry(model.teamError!, model.loadTeams);
    }
    if (model.teams.isEmpty) {
      return const Text(
        'You can browse players. Invitations require a team you captain in this sport.',
        style: TextStyle(color: Colors.white70),
      );
    }
    return DropdownButton<int>(
      isExpanded: true,
      value: model.team,
      dropdownColor: const Color(0xff191e2a),
      style: const TextStyle(color: Colors.white),
      hint: const Text(
        'Select your team',
        style: TextStyle(color: Colors.white70),
      ),
      items: [
        for (final entry in model.teams.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: model.selectTeam,
    );
  }

  Widget result(RowData row) {
    if (model.players) {
      final id = positiveId(row['user_id'])!;
      return PlaygroundPlayerCard(
        player: row,
        sent: model.invited.contains((model.team, id)),
        sending: model.sending.contains((model.team, id)),
        onInvite: model.team == null ? null : () => invite(id),
      );
    }
    final pending = joining.contains(positiveId(row['id']));
    return PlaygroundTeamCard(
      team: row,
      onJoin: pending ? null : () => join(row),
      onTap: pending
          ? null
          : () async {
              final sent = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => TeamDetailScreen(team: row)),
              );
              if (mounted && sent == true) model.resetResults();
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<MarketplaceProvider>();
    final selected = model.sport;
    final roles = selected?.roles ?? <int, String>{};
    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 10),
                    Text(
                      model.players ? 'Find Player' : 'Join Team',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Refresh',
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: Colors.white70,
                      ),
                      onPressed: model.loading || model.availability.busy
                          ? null
                          : model.refresh,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: model.refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    children: [
                      if (model.loading)
                        const Center(child: CircularProgressIndicator())
                      else if (model.loadError != null)
                        retry(model.loadError!, model.refresh)
                      else if (selected != null) ...[
                        LimeSportChips(
                          sports: [
                            for (final s in model.sports)
                              (
                                switch (s.name.toLowerCase()) {
                                  'cricket' => Icons.sports_cricket_rounded,
                                  'football' => Icons.sports_soccer_rounded,
                                  _ => Icons.sports_rounded,
                                },
                                s.name,
                              ),
                          ],
                          selectedIndex: model.sports.indexOf(selected),
                          onSelect: (i) {
                            if (model.sport == model.sports[i]) return;
                            model.changeSport(model.sports[i]);
                            switchMode();
                          },
                        ),
                        const SizedBox(height: 14),
                        availabilityCard(selected),
                        const SizedBox(height: 12),
                        PlayerCaptainToggle(
                          isPlayer: !model.players,
                          onChanged: (isPlayer) {
                            if (model.players == !isPlayer) return;
                            model.changeMode(!isPlayer);
                            switchMode();
                          },
                        ),
                        const SizedBox(height: 14),
                        if (model.players) teamSelector(),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: editFilters,
                            icon: const Icon(Icons.tune_rounded, size: 18),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white70,
                            ),
                            label: Text(
                              model.filters == noFilters
                                  ? (model.players
                                        ? 'City and distance'
                                        : 'Distance filter')
                                  : [
                                      if (model.filters.city.isNotEmpty)
                                        model.filters.city,
                                      if (model.filters.origin != null)
                                        model.filters.radius == null
                                            ? 'Near me'
                                            : 'Within ${model.filters.radius} km',
                                    ].join(' • '),
                            ),
                          ),
                        ),
                        if (model.players) ...[
                          TextField(
                            controller: search,
                            maxLength: 100,
                            onChanged: model.searchByName,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: 'Search players by name',
                              hintStyle: const TextStyle(color: Colors.white54),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Colors.white54,
                              ),
                              filled: true,
                              fillColor: AppColors.glassFillLighter,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          if (roles.isNotEmpty)
                            RoleUnderlineFilters(
                              roles: ['All', ...roles.values],
                              selectedIndex:
                                  roles.keys.toList().indexOf(
                                    model.role ?? -1,
                                  ) +
                                  1,
                              onSelect: (i) {
                                model.applyRole(
                                  i == 0 ? null : roles.keys.elementAt(i - 1),
                                );
                              },
                            ),
                        ],
                        const SizedBox(height: 16),
                        for (final row in model.results.items) result(row),
                        if (model.results.loading ||
                            model.debounce?.isActive == true)
                          const Center(
                            child: CircularProgressIndicator(
                              color: playgroundLime,
                            ),
                          )
                        else if (model.results.error != null)
                          retry(model.results.error!, model.fetch)
                        else if (model.results.more)
                          TextButton(
                            onPressed: model.fetch,
                            child: const Text(
                              'Load more',
                              style: TextStyle(color: playgroundLime),
                            ),
                          )
                        else if (model.results.items.isEmpty)
                          Text(
                            model.players
                                ? 'No available players found.'
                                : 'No teams found.',
                            style: const TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
