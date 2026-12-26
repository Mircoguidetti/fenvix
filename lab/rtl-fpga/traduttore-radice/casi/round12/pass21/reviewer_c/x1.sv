// more siblings by name/instance
interface bus; logic [3:0] s; logic v; endinterface
module arr(input clk, input [3:0] x, output logic [1:0] o);
 bus b[2](); assign b[0].s = x; assign b[1].s = ~x;
 always_comb unique if (b[0].s[0] == 1'b0) o = 1; else if (b[1].s[0] == 1'b1) o = 2; else o = 0;
endmodule
module gen(input clk, input [3:0] x, output logic [1:0] o);
 for (genvar i = 0; i < 2; i++) begin : g logic [1:0] w; assign w = x[2*i +: 2]; end
 always_comb unique if (g[0].w == 2'd1) o = 1; else if (g[1].w == 2'd2) o = 2; else o = 0;
endmodule
module arrv(input clk, input [3:0] x, output logic [1:0] o);
 logic [1:0] w [2]; assign w[0] = x[1:0]; assign w[1] = x[3:2];
 always_comb unique if (w[0] == 2'd1) o = 1; else if (w[1] == 2'd2) o = 2; else o = 0;
endmodule
module sl(input clk, input [3:0] x, output logic [1:0] o);
 always_comb unique if (x[2:0] == 3'd2) o = 1; else if (x[3:0] == 4'd10) o = 2; else o = 0;
endmodule
module red(input clk, input [3:0] x, output logic [1:0] o);
 always_comb unique if (|x[1:0]) o = 1; else if (!(|x[3:2])) o = 2; else o = 0;
endmodule
module cat(input clk, input [3:0] x, output logic [1:0] o);
 always_comb unique if ({x[0], 1'b0} == 2'd0) o = 1; else if ({x[0], 1'b1} == 2'd1) o = 2; else o = 0;
endmodule
module sgn(input clk, input signed [3:0] x, output logic [1:0] o);
 always_comb unique if (x < 0) o = 1; else if (x == -1) o = 2; else o = 0;
endmodule
module sgn2(input clk, input signed [3:0] x, output logic [1:0] o);
 always_comb unique if (x == 4'd15) o = 1; else if (x == -1) o = 2; else o = 0;
endmodule
