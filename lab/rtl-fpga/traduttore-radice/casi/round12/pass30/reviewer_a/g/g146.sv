module g146(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd511;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction
  struct packed {logic [2:0] h; logic [3:0] p; logic [1:0] t;} v0;
  logic [5:2] v1;
  logic [3:0] v2;
  genvar g; generate for (g = 2; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 5;
    always @(posedge clk) begin v0.p[g * 1] <= d[0] ^ e; v1[(g > 1) ? g : g + 3] <= d[0] ^ e; if (g < 3) v2[-g] <= d[g]; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
