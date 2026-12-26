module g35(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd3465;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [7:0] v0;
  logic [9:2] v1;
  logic [1:0] v2 [8];
    always @(posedge clk) begin if (3'd4 < 8) v0[3'd4 +: 2] <= {e, e}; end
    always @(posedge clk) begin v1[g << 1] <= d[0] ^ e; end
    always @(posedge clk) begin if (3'(g * 2) < 8) v2[3'(g * 2)] <= {e, e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = {v2[0],v2[1],v2[2],v2[3],v2[4],v2[5],v2[6],v2[7]};  end endgenerate
endmodule
