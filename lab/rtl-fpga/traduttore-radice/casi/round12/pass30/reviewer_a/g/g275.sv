module g275(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [11:0] T = 12'd3886;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction
  struct packed {logic [2:0] h; logic [2:0] p; logic [1:0] t;} v0;
  struct packed {logic [2:0] h; logic [2:0] p; logic [1:0] t;} v1;
  logic [2:0] v2;
  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 4;
    always @(posedge clk) begin if (e) v0.p[-g] <= d[0] ^ e; end
    always @(posedge clk) begin if (L < 3) v1.p[L] <= e; end
    always @(posedge clk) begin if (e) v2[g << 1 +: 2] <= {e, e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
