module g27(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [11:0] T = 12'd3259;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction
  logic [1:0] v0 [6];
  logic [5:0] v1;
  logic [5:0] v2;
  genvar g; generate for (g = 3; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 7;
    always @(posedge clk) begin v0[$clog2(g + 3)] <= {e, d[g]}; if (-g < 6) v1[-g +: 2] <= {e, d[g]}; if (e) v2[1 - g] <= e; end
  end endgenerate
  assign o0 = {v0[0],v0[1],v0[2],v0[3],v0[4],v0[5]};
  assign o1 = v1;
  assign o2 = v2;
endmodule
