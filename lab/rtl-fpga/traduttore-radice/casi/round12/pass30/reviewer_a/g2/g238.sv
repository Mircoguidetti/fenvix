module g238(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd36;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction

  genvar g; generate for (g = 1; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 6;
  logic [4:0][1:0] v0;
  logic [1:0] v1 [5];
  logic [4:0] v2;
    always @(posedge clk) begin v0[4 - g] <= {e, e}; end
    always @(posedge clk) begin if (e) v1[L + 1] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin v2[0 - g] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = {v1[0],v1[1],v1[2],v1[3],v1[4]};
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
