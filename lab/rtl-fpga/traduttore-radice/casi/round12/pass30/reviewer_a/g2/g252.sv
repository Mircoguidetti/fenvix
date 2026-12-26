module g252(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd3;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [9:2] v0;
  logic [9:2] v1;
  logic [9:2] v2;
    always @(posedge clk) begin v0[T[g*3 +: 3]] <= d[0] ^ e; end
    always @(posedge clk) begin v1[T[g*3 +: 3]] <= d[g]; end
    always @(posedge clk) begin v2[g ^ 4] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
