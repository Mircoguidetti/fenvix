module g5(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [11:0] T = 12'd679;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction
  logic [9:2] v0;
  logic [7:0] v1;
  logic [7:0][1:0] v2;
  genvar g; generate for (g = 3; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 9;
    always @(posedge clk) begin if (e) v0[g << 1] <= d[0] ^ e; v1[T[g*3 +: 3] +: 2] <= {e, d[0] ^ e}; v2[g + 0] <= {e, d[g]}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
