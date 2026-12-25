interface pif #(parameter type T = logic [1:0]); T d; localparam int W = $bits(T); endinterface
module puse(pif p, output [7:0] w, output logic [15:0] o); assign w = p.W; assign o = 16'(p.d) + 1; endmodule
module if_param_type(input clk, input [8:0] a, output [7:0] w, w2, output [15:0] o, o2); pif #(.T(logic signed [8:0])) p(); pif q(); assign p.d = a; assign q.d = a[4:3]; puse u(p, w, o); puse v(q, w2, o2); endmodule
