module g300(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [11:0] T = 12'd1236;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction
  logic [1:0] v0 [8];
  logic [1:0] v1 [8];
  logic [9:2] v2;
  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 9;
    always @(posedge clk) begin if (fn(g) < 8) v0[fn(g)] <= {e, d[g]}; if (g ^ 1 < 8) v1[g ^ 1] <= {e, e}; if (g < 7) v2[7 - g] <= e; end
  end endgenerate
  assign o0 = {v0[0],v0[1],v0[2],v0[3],v0[4],v0[5],v0[6],v0[7]};
  assign o1 = {v1[0],v1[1],v1[2],v1[3],v1[4],v1[5],v1[6],v1[7]};
  assign o2 = v2;
endmodule
