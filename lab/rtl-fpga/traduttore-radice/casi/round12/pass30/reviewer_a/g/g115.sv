module g115(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd455;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  logic [4:0] v0;
  struct packed {logic [2:0] h; logic [4:0] p; logic [1:0] t;} v1;
  logic [4:0] v2;
  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin v0[5 - 1 - L] <= e; v1.p[L + 1] <= e; if (3'd0 < 5) v2[3'd0 +: 2] <= {e, d[g]}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
