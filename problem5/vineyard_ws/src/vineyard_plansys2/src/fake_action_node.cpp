#include <memory>
#include <string>
#include <vector>

#include "plansys2_executor/ActionExecutorClient.hpp"
#include "rclcpp/rclcpp.hpp"

class FakeActionNode : public plansys2::ActionExecutorClient
{
public:
  FakeActionNode(const std::string & node_name, const std::string & action_name)
  : plansys2::ActionExecutorClient(node_name),
    action_name_(action_name),
    progress_(0.0)
  {
    set_parameter(rclcpp::Parameter("action_name", action_name_));
    // Optional parameter to test failure handling (default: false)
    declare_parameter("fail_action", false);
  }

protected:
  // Reset progress if the action is deactivated/cancelled by the executor
  rclcpp_lifecycle::node_interfaces::LifecycleNodeInterface::CallbackReturn
  on_deactivate(const rclcpp_lifecycle::State & previous_state) override
  {
    if (progress_ > 0.0 && progress_ < 1.0) {
      RCLCPP_WARN(
        get_logger(), "[%s] CANCELLED/DEACTIVATED at %.0f%%",
        action_name_.c_str(), progress_ * 100.0);
    }
    progress_ = 0.0;
    return plansys2::ActionExecutorClient::on_deactivate(previous_state);
  }

private:
  void do_work() {
    bool should_fail = false;
    get_parameter("fail_action", should_fail);

    if (progress_ < 1.0) {
      progress_ += 0.25;

      auto args = get_arguments();
      std::string args_str;
      for (const auto & arg : args) {
        args_str += arg + " ";
      }

      // Controlled simulation of a failure midway through execution
      if (should_fail && progress_ >= 0.5) {
        RCLCPP_ERROR(
          get_logger(), "[%s] FAILED (%s) - Progress: %.0f%%",
          action_name_.c_str(), args_str.c_str(), progress_ * 100.0);
        finish(false, progress_, action_name_ + " failed");
        progress_ = 0.0;
        return;
      }

      send_feedback(progress_, action_name_ + " in progress...");

      RCLCPP_INFO(
        get_logger(), "[%s] Executing (%s) - Progress: %.0f%%",
        action_name_.c_str(), args_str.c_str(), progress_ * 100.0);
    } else {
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
  if (argc > 1) {
    action_name = argv[1];
  }

  std::string node_name = action_name;
  for (char & c : node_name) {
    if (c == '-') {
      c = '_';
    }
  }
  node_name += "_action_node";

  auto node = std::make_shared<FakeActionNode>(node_name, action_name);

  node->trigger_transition(lifecycle_msgs::msg::Transition::TRANSITION_CONFIGURE);

  rclcpp::spin(node->get_node_base_interface());
  rclcpp::shutdown();

  return 0;
}