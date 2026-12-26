module g69(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd23;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction
  logic [2:0] v0;
  struct packed {logic [2:0] h; logic [2:0] p; logic [1:0] t;} v1;
  logic [2:0] v2;
  genvar g; generate for (g = 1; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 4;
    always @(posedge clk) begin if (3'd6 < 3) v0[3'd6 +: 2] <= {e, d[g]}; v1.p[g ^ 6] <= e; if (2 - g < 3) v2[2 - g +: 2] <= {e, d[g]}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
