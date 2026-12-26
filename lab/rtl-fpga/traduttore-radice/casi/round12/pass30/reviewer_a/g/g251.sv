module g251(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [14:0] T = 15'd26221;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction
  logic [7:2] v0;
  logic [5:0][1:0] v1;
  logic [5:0] v2;
  genvar g; generate for (g = 4; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 7;
    always @(posedge clk) begin if (e) v0[L] <= e; end
    always @(posedge clk) begin if (g < 5) v1[g] <= {e, d[g]}; end
    always @(posedge clk) begin v2[3'(g * 2)] <= d[g]; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
