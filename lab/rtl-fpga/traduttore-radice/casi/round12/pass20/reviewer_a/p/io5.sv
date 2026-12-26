module u(input [7:0] p, output logic [7:0] q); always_comb q = p; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [2]; u i(.p(a), .q(m[0])); u j(.p(b), .q(m[1])); assign o = {m[0], m[1]}; assign e = {a, b};
endmodule
