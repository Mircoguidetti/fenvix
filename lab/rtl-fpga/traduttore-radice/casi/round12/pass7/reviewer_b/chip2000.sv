//C clk=2
module prim_flop #(parameter W=1)(input clk_i, input rst_ni, input [W-1:0] d_i, output logic [W-1:0] q_o); always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) q_o <= '0; else q_o <= d_i; endmodule
module stage #(parameter K=0)(input clk, input rst_n, input [7:0] a, output [7:0] y); wire [7:0] n = a + 8'(K) ^ {a[3:0], a[7:4]}; prim_flop #(8) u(.clk_i(clk), .rst_ni(rst_n), .d_i(n), .q_o(y)); endmodule
module lane #(parameter K=0)(input clk, input rst_n, input [7:0] a, output [7:0] y); wire [7:0] w [9]; assign w[0] = a; for (genvar i=0;i<8;i++) stage #(K+i) s(clk, rst_n, w[i], w[i+1]); assign y = w[8]; endmodule
module chip2000(input clk, input rst_n, input [7:0] a, output [7:0] y); wire [7:0] v [251]; assign v[0] = a; for (genvar i=0;i<250;i++) lane #(i%4) l(clk, rst_n, v[i], v[i+1]); assign y = v[250]; endmodule
