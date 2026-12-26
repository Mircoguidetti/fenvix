module g191(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd247;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [7:0][1:0] v0;
  logic [7:0][1:0] v1;
  logic [1:0] v2 [8];
    always @(posedge clk) begin if (8 - 1 - L < 8) v0[8 - 1 - L] <= {e, e}; if (g < 7) v1[3'd4] <= {e, d[0] ^ e}; v2[L + 1] <= {e, d[g]}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = {v2[0],v2[1],v2[2],v2[3],v2[4],v2[5],v2[6],v2[7]};  end endgenerate
endmodule
