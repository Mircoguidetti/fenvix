module c_za_g_3(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd63;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 1; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 5;
  logic [1:0] v0 [4];
  logic [1:0] v1 [4];
  logic [3:0] v2;
    always @(posedge clk) begin v0[L] <= {e, d[g]}; end
    always @(posedge clk) begin v1[1 - g] <= {e, d[g]}; end
    always @(posedge clk) begin if (3 - g < 4) v2[3 - g +: 2] <= {e, e}; end
  assign o0[32*g +: 32] = {v0[0],v0[1],v0[2],v0[3]};
  assign o1[32*g +: 32] = {v1[0],v1[1],v1[2],v1[3]};
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
