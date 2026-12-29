module t(input logic clk, rst_n, input logic fill, clean, input logic [7:0] fa, ca, ra, output logic dq, input logic [15:0] x, y, output logic [16:0] s);
  logic [255:0] dirty;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) dirty <= '0; else begin if (fill) dirty[fa] <= 1'b1; if (clean) dirty[ca] <= 1'b0; end
  always_ff @(posedge clk) dq <= dirty[ra];
  logic [16:0] c; assign c[0] = 1'b0; assign s[16] = c[16];
  for (genvar i=0;i<16;i++) begin : fa_ assign s[i] = x[i]^y[i]^c[i]; assign c[i+1] = x[i]&y[i] | c[i]&(x[i]^y[i]); end
endmodule
