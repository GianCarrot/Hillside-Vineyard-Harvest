#include <memory>
#include <string>
#include <vector>

#include "plansys2_executor/ActionExecutorClient.hpp"
#include "rclcpp/rclcpp.hpp"

class FakeActionNode : public plansys2::ActionExecutorClient
{
public:
  FakeActionNode(const std::string & node_name, const std::string & action_name)
  : plansys2::ActionExecutorClient(node_name, std::chrono::milliseconds(500)),
    action_name_(action_name),
    progress_(0.0)
  {
    set_parameter(rclcpp::Parameter("action_name", action_name_));
  }

private:
  void do_work(){
    if (progress_ < 1.0) {
      progress_ += 0.25;
      send_feedback(progress_, action_name_ + " in progress...");

      auto args = get_arguments();
      std::string args_str;
      for (const auto & arg : args) {
        args_str += arg + " ";
      }

      RCLCPP_INFO(
        get_logger(), "[%s] Executing (%s) - Progress: %.0f%%",
        action_name_.c_str(), args_str.c_str(), progress_ * 100.0);
    } 
    else {
      finish(true, 1.0, action_name_ + " completed");
      progress_ = 0.0;
      RCLCPP_INFO(get_logger(), "[%s] COMPLETED", action_name_.c_str());
    }
  }

  std::string action_name_;
  float progress_;
};

int main(int argc, char ** argv) {
  rclcpp::init(argc, argv);

  std::string action_name = "move-picker-flat";
  
  if (argc > 1) 
    action_name = argv[1];

  std::string node_name = action_name;
  
  for (char & c : node_name) {
    if (c == '-') c = '_';
  }
  
  node_name += "_action_node";

  auto node = std::make_shared<FakeActionNode>(node_name, action_name);

  node->trigger_transition(lifecycle_msgs::msg::Transition::TRANSITION_CONFIGURE);

  rclcpp::spin(node->get_node_base_interface());
  rclcpp::shutdown();

  return 0;
}