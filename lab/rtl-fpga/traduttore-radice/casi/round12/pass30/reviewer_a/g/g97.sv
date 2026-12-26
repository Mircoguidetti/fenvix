module g97(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [14:0] T = 15'd9108;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction
  logic [1:0] v0 [4];
  logic [5:2] v1;
  logic [3:0][1:0] v2;
  genvar g; generate for (g = 4; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 5;
    always @(posedge clk) begin v0[g + 0] <= {e, d[g]}; if (3'(g * 2) < 4) v1[3'(g * 2)] <= d[0] ^ e; v2[g] <= {e, e}; end
  end endgenerate
  assign o0 = {v0[0],v0[1],v0[2],v0[3]};
  assign o1 = v1;
  assign o2 = v2;
endmodule
