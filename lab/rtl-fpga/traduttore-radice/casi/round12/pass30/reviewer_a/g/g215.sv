module g215(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [11:0] T = 12'd898;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction
  logic [2:0] v0;
  logic [4:2] v1;
  struct packed {logic [2:0] h; logic [2:0] p; logic [1:0] t;} v2;
  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 4;
    always @(posedge clk) begin if (g < 2) v0[0 - g] <= d[0] ^ e; end
    always @(posedge clk) begin if (g < 2) v1[-g] <= d[g]; end
    always @(posedge clk) begin v2.p[L + 1] <= d[0] ^ e; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
