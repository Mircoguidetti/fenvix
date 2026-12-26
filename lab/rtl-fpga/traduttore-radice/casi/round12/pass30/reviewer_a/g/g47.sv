module g47(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd50;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  logic [4:0][1:0] v0;
  logic [6:2] v1;
  logic [4:0] v2;
  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin if (e) v0[g * 3] <= {e, e}; end
    always @(posedge clk) begin v1[fn(g)] <= d[g]; end
    always @(posedge clk) begin if (g < 4) v2[(g > 1) ? g : g + 4 +: 2] <= {e, e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
