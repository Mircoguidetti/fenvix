class C #(parameter W=4); static function automatic logic [W-1:0] f(logic [W-1:0] x); return x+1; endfunction endclass
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={C#(4)::f(a),C#(8)::f(a)}; assign r={4'(a+1),8'(a+1)};

endmodule
