module g189(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd366;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 7;
  logic [5:0] v0;
  logic [1:0] v1 [6];
  logic [5:0] v2;
    always @(posedge clk) begin if (L < 6) v0[L +: 2] <= {e, e}; end
    always @(posedge clk) begin if (e) v1[g + 3] <= {e, d[g]}; end
    always @(posedge clk) begin if (g < 5) v2[3'd6 +: 2] <= {e, e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = {v1[0],v1[1],v1[2],v1[3],v1[4],v1[5]};
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
