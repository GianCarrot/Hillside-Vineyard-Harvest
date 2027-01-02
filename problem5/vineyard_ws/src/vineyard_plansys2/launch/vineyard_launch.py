import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import IncludeLaunchDescription
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch_ros.actions import Node

def generate_launch_description():
    pkg_dir = get_package_share_directory('vineyard_plansys2')
    domain_file = os.path.join(pkg_dir, 'pddl', 'domain.pddl')

    plansys2_cmd = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            os.path.join(
                get_package_share_directory('plansys2_bringup'),
                'launch',
                'plansys2_bringup_launch_monolithic.py'
            )
        ),
        launch_arguments={
            'model_file': domain_file,
        }.items()
    )

    actions = [
        'move-picker-flat',
        'move-picker-steep',
        'harvest-vineyard-row-on-trailer',
        'move-hauler-flat',
        'move-hauler-steep',
        'load-crate-onto-trailer',
        'unload-crate-from-trailer',
        'wash-crate',
        'unload-crate-into-tank',
    ]

    ld = LaunchDescription()
    ld.add_action(plansys2_cmd)

    for action in actions:
        node_name = action.replace('-', '_') + '_action_node'
        action_node = Node(
            package='vineyard_plansys2',
            executable='fake_action_node',
            name=node_name,
            arguments=[action],
            output='screen'
        )
        ld.add_action(action_node)

    return ld