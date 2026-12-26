module sga(input clk, input signed [3:0] p, input [1:0] d, output logic [7:0][1:0] o); always_ff @(posedge clk) if (p >= 0) o[p] <= d; endmodule
module sgb(input clk, input signed [3:0] p, input [1:0] d, output logic [15:0][1:0] o); always_ff @(posedge clk) if (p < 0) o[-p] <= d; else o[p[2:0]] <= d; endmodule
module sgc(input clk, input [3:0] p, input [1:0] d, output logic [15:0][1:0] o); always_ff @(posedge clk) o[p] <= d; endmodule
module sgd(input clk, input [2:0] p, input [1:0] d, output logic [7:0][1:0] o); always_ff @(posedge clk) for (int i = 0; i < 8; i++) if (p == i) o[i] <= d; endmodule
module sge(input clk, input signed [3:0] p, input [1:0] d, output logic [15:0][1:0] o); always_ff @(posedge clk) o[$unsigned(p)] <= d; endmodule
