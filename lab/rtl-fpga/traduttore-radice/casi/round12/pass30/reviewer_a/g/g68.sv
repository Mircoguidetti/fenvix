module g68(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd37;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v0;
  logic [5:0] v1;
  logic [5:0] v2;
  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 7;
    always @(posedge clk) begin if (4'd14 < 6) v0.p[4'd14] <= e; if (g < 5) v1[5 - g +: 2] <= {e, e}; v2[4'd4 +: 2] <= {e, d[g]}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
