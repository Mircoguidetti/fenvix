module g180(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd49;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 5;
  logic [5:2] v0;
  logic [5:2] v1;
  logic [1:0] v2 [4];
    always @(posedge clk) begin v0[1 - g] <= d[g]; end
    always @(posedge clk) begin if (0 - g < 4) v1[0 - g] <= d[g]; end
    always @(posedge clk) begin if (fn(g) < 4) v2[fn(g)] <= {e, d[g]}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = {v2[0],v2[1],v2[2],v2[3]};  end endgenerate
endmodule
