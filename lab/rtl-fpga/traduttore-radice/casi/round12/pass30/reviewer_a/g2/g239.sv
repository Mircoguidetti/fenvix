module g239(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd222;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction

  genvar g; generate for (g = 2; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 4;
  logic [4:2] v0;
  logic [1:0] v1 [3];
  logic [1:0] v2 [3];
    always @(posedge clk) begin if (g + 3 < 3) v0[g + 3] <= d[g]; if (L + 1 < 3) v1[L + 1] <= {e, d[0] ^ e}; if (2 - g < 3) v2[2 - g] <= {e, d[0] ^ e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = {v1[0],v1[1],v1[2]};
  assign o2[32*g +: 32] = {v2[0],v2[1],v2[2]};  end endgenerate
endmodule
