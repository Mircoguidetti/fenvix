module g168(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd2722;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 4;
  logic [2:0][1:0] v0;
  logic [2:0] v1;
  logic [2:0] v2;
    always @(posedge clk) begin v0[$clog2(g + 3)] <= {e, d[g]}; end
    always @(posedge clk) begin v1[-g] <= d[0] ^ e; end
    always @(posedge clk) begin if (e) v2[g + 2] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
