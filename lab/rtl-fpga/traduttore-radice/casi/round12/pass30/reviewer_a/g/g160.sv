module g160(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [11:0] T = 12'd2898;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction
  logic [2:0][1:0] v0;
  logic [2:0] v1;
  logic [1:0] v2 [3];
  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 4;
    always @(posedge clk) begin if (g + 2 < 3) v0[g + 2] <= {e, d[g]}; end
    always @(posedge clk) begin if (-g < 3) v1[-g] <= d[0] ^ e; end
    always @(posedge clk) begin v2[L] <= {e, d[0] ^ e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = {v2[0],v2[1],v2[2]};
endmodule
