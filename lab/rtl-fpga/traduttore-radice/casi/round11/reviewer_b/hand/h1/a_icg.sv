//C clk=2
module a_icg(input clk, input rst_n, input en, input te, input [7:0] d, output reg [7:0] q, output reg [7:0] c);
 reg l; always_latch if (!clk) l <= en | te; wire g = clk & l; always_ff @(posedge g or negedge rst_n) if (!rst_n) q <= 8'h3c; else q <= d; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= c + q;
endmodule
