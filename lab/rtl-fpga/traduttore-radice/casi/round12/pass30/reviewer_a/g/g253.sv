module g253(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [14:0] T = 15'd5765;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction
  logic [7:0][1:0] v0;
  logic [9:2] v1;
  logic [7:0][1:0] v2;
  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 9;
    always @(posedge clk) begin if (8 - 1 - L < 8) v0[8 - 1 - L] <= {e, d[g]}; end
    always @(posedge clk) begin if ($clog2(g + 3) < 8) v1[$clog2(g + 3)] <= e; end
    always @(posedge clk) begin v2[3'(g * 2)] <= {e, d[0] ^ e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
