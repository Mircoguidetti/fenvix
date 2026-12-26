module g260(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd46;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 5;
  logic [3:0][1:0] v0;
  logic [3:0] v1;
  logic [5:2] v2;
    always @(posedge clk) begin if (g < 3) v0[T[g*3 +: 3]] <= {e, e}; end
    always @(posedge clk) begin if ($clog2(g + 3) < 4) v1[$clog2(g + 3)] <= e; end
    always @(posedge clk) begin v2[g] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
