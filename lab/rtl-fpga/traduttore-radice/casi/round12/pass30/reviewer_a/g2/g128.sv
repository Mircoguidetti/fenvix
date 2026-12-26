module g128(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd4630;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 4; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 5;
  struct packed {logic [2:0] h; logic [3:0] p; logic [1:0] t;} v0;
  logic [3:0] v1;
  logic [1:0] v2 [4];
    always @(posedge clk) begin if (4'd8 < 4) v0.p[4'd8] <= d[0] ^ e; if (g < 3) v1[$clog2(g + 3)] <= d[g]; v2[T[g*3 +: 3]] <= {e, d[0] ^ e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = {v2[0],v2[1],v2[2],v2[3]};  end endgenerate
endmodule
