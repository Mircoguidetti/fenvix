module p_ctl(input clk, input a, output reg r); initial r = 1; always @(posedge clk) r <= a; endmodule
module p_c(input clk, input a, input b, input [1:0] sel, output reg [7:0] grant, output ready);
  wire r; p_ctl c(clk, a, r); reg [7:0] mask = 8'hf0;
  always @(*) begin grant = 8'h00; case (sel) 2'd0: grant = mask; 2'd1: grant = ~mask; default: grant = {8{r}}; endcase end
  assign ready = r & ~b;
  always @(posedge clk) if (b) mask <= {mask[6:0], mask[7]};
endmodule
