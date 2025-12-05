#include <rclcpp/rclcpp.hpp>
#include "drake/common/text_logging.h"



int main(int argc, char** argv) {
    rclcpp::init(argc, argv);
    drake::log()->info("===============================================================");
    drake::log()->info(" Robot Control Main Starting...");
    drake::log()->info("===============================================================");
}
