module g287(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd24;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [1:0] v0 [8];
  logic [7:0] v1;
  logic [7:0] v2;
    always @(posedge clk) begin if ((g > 1) ? g : g + 7 < 8) v0[(g > 1) ? g : g + 7] <= {e, d[0] ^ e}; if (e) v1[4'd5 +: 2] <= {e, d[0] ^ e}; if (1 - g < 8) v2[1 - g +: 2] <= {e, e}; end
  assign o0[32*g +: 32] = {v0[0],v0[1],v0[2],v0[3],v0[4],v0[5],v0[6],v0[7]};
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
