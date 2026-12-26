module g84(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd17;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  logic [4:0][1:0] v0;
  struct packed {logic [2:0] h; logic [4:0] p; logic [1:0] t;} v1;
  logic [4:0] v2;
  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin if (4'd4 < 5) v0[4'd4] <= {e, d[g]}; if (g < 4) v1.p[g * 3] <= d[0] ^ e; if (e) v2[L] <= d[g]; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
