module regs3(input logic clk, rst, input logic [15:0] a, b, input logic [31:0] k, input logic [7:0] d, output logic [7:0] q, output logic e);
  always_ff @(posedge clk) begin
    e <= 0;
    if (rst) q <= 0;
    else if (a == 16'h1234) begin
      if (b == 16'hBEEF) begin q <= d; e <= 1; end
      else q <= q + 1;
    end
    if (k == 32'hCAFE_BABE) e <= 1;
  end
endmodule
