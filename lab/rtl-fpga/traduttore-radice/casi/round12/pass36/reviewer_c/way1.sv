// two ways of a small cache: valid/dirty bits in one vector, data in a memory [way][set]
module t(input logic clk, rst_n, input logic fill, clean, we, way, input logic [7:0] fa, ca, input logic [6:0] a, input logic [31:0] d, output logic [31:0] q, output logic dq);
  logic [255:0] dirty; logic [31:0] m [256];
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) dirty <= '0;
    else begin
      if (fill) dirty[fa] <= 1'b1;
      if (clean) dirty[ca] <= 1'b0;
    end
  always_ff @(posedge clk) begin if (we) m[{way, a}] <= d; q <= m[{~way, a}]; dq <= dirty[{way, a}]; end
endmodule
