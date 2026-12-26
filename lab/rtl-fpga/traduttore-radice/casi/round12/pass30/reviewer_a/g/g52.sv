module g52(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd60;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  logic [6:2] v0;
  logic [1:0] v1 [5];
  logic [4:0] v2;
  genvar g; generate for (g = 1; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin v0[fn(g)] <= e; v1[4 - g] <= {e, d[0] ^ e}; v2[1 - g +: 2] <= {e, d[0] ^ e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = {v1[0],v1[1],v1[2],v1[3],v1[4]};
  assign o2 = v2;
endmodule
