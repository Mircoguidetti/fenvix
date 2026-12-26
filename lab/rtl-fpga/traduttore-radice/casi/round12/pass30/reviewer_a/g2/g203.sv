module g203(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd51;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction

  genvar g; generate for (g = 1; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 4;
  logic [2:0][1:0] v0;
  logic [4:2] v1;
  logic [4:2] v2;
    always @(posedge clk) begin v0[g << 1] <= {e, e}; if (e) v1[L] <= d[g]; v2[1 - g] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
