//C clk=2
module p_sticky(input clk, input rst_n, input set, input clr, input [3:0] d, output reg flag, output reg [3:0] v); always @(posedge clk or negedge rst_n) if (!rst_n) flag <= 0; else if (clr) flag <= 0; always @(posedge clk) if (set) flag <= 1; always @(posedge clk or negedge rst_n) if (!rst_n) v <= 0; else v <= d; always @(posedge clk) if (set) v[0] <= 1; endmodule
