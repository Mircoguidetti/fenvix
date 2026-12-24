`define LOC `__FILE__, `__LINE__
module f6 #(parameter W=4)(input wire clk, input wire rst, input wire [3:0] d, output reg [3:0] q);
generate if (W > 8) begin : bad initial $display("%s:%0d W too large", `LOC); end endgenerate
always @(posedge clk) if (rst) q <= 0; else q <= q + d;
endmodule
