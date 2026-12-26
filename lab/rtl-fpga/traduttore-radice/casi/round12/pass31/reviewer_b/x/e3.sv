// clock gate enable with default; clock port with default
module gd(input clk, input en = 1'b1, output g); logic l = 1'b0; always_latch if(!clk) l = en; assign g = clk & l; endmodule
module e3(input clk, input e, input [3:0] d, output logic [3:0] a, b); wire g0, g1; gd u(.clk,.g(g0)); gd v(.clk,.en(e),.g(g1)); always_ff @(posedge g0) a<=a+d; always_ff @(posedge g1) b<=b+d; endmodule
