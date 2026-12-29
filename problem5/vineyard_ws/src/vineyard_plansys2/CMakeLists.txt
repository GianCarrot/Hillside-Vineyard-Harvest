cmake_minimum_required(VERSION 3.10)
project(vineyard_plansys2)

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

find_package(ament_cmake REQUIRED)
find_package(rclcpp REQUIRED)
find_package(plansys2_executor REQUIRED)
find_package(plansys2_msgs REQUIRED)
find_package(plansys2_problem_expert REQUIRED)
find_package(plansys2_domain_expert REQUIRED)
find_package(plansys2_planner REQUIRED)
find_package(plansys2_bt_actions REQUIRED)

add_executable(fake_action_node src/fake_action_node.cpp)

target_link_libraries(fake_action_node
  rclcpp::rclcpp
  plansys2_executor::plansys2_executor
  ${plansys2_msgs_TARGETS}
  plansys2_problem_expert::plansys2_problem_expert
  plansys2_domain_expert::plansys2_domain_expert
  plansys2_planner::plansys2_planner
  plansys2_bt_actions::plansys2_bt_actions
)

install(TARGETS
  fake_action_node
  DESTINATION lib/${PROJECT_NAME}
)

install(DIRECTORY
  launch
  pddl
  config
  DESTINATION share/${PROJECT_NAME}
)

ament_package()