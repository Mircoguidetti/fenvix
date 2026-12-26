module g49(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [11:0] T = 12'd3155;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction
  logic [2:0][1:0] v0;
  logic [4:2] v1;
  logic [2:0] v2;
  genvar g; generate for (g = 3; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 4;
    always @(posedge clk) begin v0[-g] <= {e, d[g]}; end
    always @(posedge clk) begin v1[L + 1] <= e; end
    always @(posedge clk) begin if (g < 2) v2[fn(g)] <= d[0] ^ e; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
