module shr1024 #(parameter W=1024)(input logic clk, input logic [W-1:0] d, input logic [6:0] sh, input logic [7:0] len, output logic [W-1:0] q, output logic [W/8-1:0] s);
  logic [2*W-1:0] t; logic [W-1:0] h; always_ff @(posedge clk) h <= d; assign t = {d, h} >> {sh, 3'b0}; always_ff @(posedge clk) begin q <= t[W-1:0]; s <= (W/8)'((129'd1 << len) - 1) << sh; end
endmodule
