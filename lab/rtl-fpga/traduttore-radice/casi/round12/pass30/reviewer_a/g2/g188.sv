module g188(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd2338;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 5;
  logic [3:0] v0;
  logic [3:0] v1;
  logic [3:0] v2;
    always @(posedge clk) begin if (g ^ 6 < 4) v0[g ^ 6] <= d[g]; end
    always @(posedge clk) begin if (L + 1 < 4) v1[L + 1] <= d[g]; end
    always @(posedge clk) begin if (g < 3) v2[3'(g * 2)] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
