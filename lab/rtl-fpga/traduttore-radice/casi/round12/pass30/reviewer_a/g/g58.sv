module g58(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd88;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction
  logic [7:0] v0;
  logic [7:0][1:0] v1;
  logic [7:0] v2;
  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 9;
    always @(posedge clk) begin if (g ^ 7 < 8) v0[g ^ 7 +: 2] <= {e, e}; end
    always @(posedge clk) begin if (e) v1[L] <= {e, e}; end
    always @(posedge clk) begin v2[g ^ 0] <= d[0] ^ e; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
