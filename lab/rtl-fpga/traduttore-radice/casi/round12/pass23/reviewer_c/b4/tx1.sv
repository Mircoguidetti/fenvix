
module tx1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); class C #(parameter int W=4); static function int f(input int x); return x+W; endfunction endclass localparam K=C#(5)::f(3); assign y=K; assign e=8; endmodule 
