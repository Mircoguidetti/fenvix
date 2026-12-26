module g65(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [11:0] T = 12'd626;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction
  logic [1:0] v0 [6];
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v1;
  logic [7:2] v2;
  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 7;
    always @(posedge clk) begin v0[L + 1] <= {e, e}; end
    always @(posedge clk) begin if (g < 5) v1.p[3'(g * 2)] <= d[0] ^ e; end
    always @(posedge clk) begin if (e) v2[L + 1] <= d[g]; end
  end endgenerate
  assign o0 = {v0[0],v0[1],v0[2],v0[3],v0[4],v0[5]};
  assign o1 = v1;
  assign o2 = v2;
endmodule
