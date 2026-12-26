module g200(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd97;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction

  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 4;
  logic [4:2] v0;
  logic [2:0][1:0] v1;
  logic [4:2] v2;
    always @(posedge clk) begin v0[3'(g * 2)] <= e; end
    always @(posedge clk) begin if ($clog2(g + 3) < 3) v1[$clog2(g + 3)] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin v2[g] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
