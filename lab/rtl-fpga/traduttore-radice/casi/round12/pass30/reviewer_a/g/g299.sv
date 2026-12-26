module g299(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd133;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  logic [4:0] v0;
  logic [4:0][1:0] v1;
  logic [4:0] v2;
  genvar g; generate for (g = 2; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin if ((g > 1) ? g : g + 4 < 5) v0[(g > 1) ? g : g + 4] <= d[0] ^ e; if (0 - g < 5) v1[0 - g] <= {e, d[0] ^ e}; if (e) v2[5 - 1 - L] <= d[g]; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
