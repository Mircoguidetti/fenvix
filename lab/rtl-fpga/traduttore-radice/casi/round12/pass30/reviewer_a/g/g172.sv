module g172(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd218;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  logic [4:0] v0;
  logic [6:2] v1;
  logic [4:0] v2;
  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin if (g < 4) v0[L +: 2] <= {e, d[0] ^ e}; v1[3'd6] <= e; v2[fn(g) +: 2] <= {e, e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
