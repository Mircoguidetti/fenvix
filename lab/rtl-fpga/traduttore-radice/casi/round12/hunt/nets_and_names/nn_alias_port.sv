module ap(.x(p), .y({hi, lo})); input p; output hi, lo; assign hi = p; assign lo = ~p; endmodule
module nn_alias_port(input clk, input a, output [1:0] q); ap u(.x(a), .y(q)); endmodule
