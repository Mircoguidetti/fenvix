//C clk=2
module b_setrst(input clk, input rst_n, input set_n, input d, input [3:0] v, output reg q, output reg [3:0] l); always @(posedge clk or negedge rst_n or negedge set_n) if (!rst_n) q <= 0; else if (!set_n) q <= 1; else q <= d; always @(posedge clk or posedge v[0]) if (v[0]) l <= v; else l <= l + 1; endmodule
