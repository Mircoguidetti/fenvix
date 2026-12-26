module g202(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [14:0] T = 15'd5807;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction
  logic [5:0][1:0] v0;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v1;
  logic [5:0][1:0] v2;
  genvar g; generate for (g = 4; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 7;
    always @(posedge clk) begin v0[-g] <= {e, d[g]}; v1.p[6 - 1 - L] <= d[0] ^ e; if (6 - 1 - L < 6) v2[6 - 1 - L] <= {e, d[0] ^ e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
