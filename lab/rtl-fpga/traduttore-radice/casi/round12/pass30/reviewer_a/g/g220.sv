module g220(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd383;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction
  logic [3:0][1:0] v0;
  logic [3:0][1:0] v1;
  logic [1:0] v2 [4];
  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 5;
    always @(posedge clk) begin v0[4 - 1 - L] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin if (g < 3) v1[g * 3] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin if (L + 1 < 4) v2[L + 1] <= {e, d[0] ^ e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = {v2[0],v2[1],v2[2],v2[3]};
endmodule
