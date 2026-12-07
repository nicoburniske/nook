from kittens.tui.handler import result_handler
from kitty.launch import launch, parse_launch_args


@result_handler(no_ui=True)
def handle_result(args, result, target_window_id, boss):
    source = boss.window_id_map.get(target_window_id)
    if source is None or (tab := source.tabref()) is None:
        return

    windows = [group.windows[0] for group in tab.windows.groups]
    index = int(args[1]) - 1
    if index < len(windows):
        tab.set_active_window(windows[index])
        return

    opts, _ = parse_launch_args([
        '--cwd=current', '--copy-env', '--source-window', f'id:{windows[0].id}',
    ])
    opts.location = 'last'
    for _ in range(len(windows), index + 1):
        launch(boss, opts, [], target_tab=tab, rc_from_window=source)


def main(args):
    pass
