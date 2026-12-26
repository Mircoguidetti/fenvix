module g279(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd2163;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 3; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 7;
  logic [5:0] v0;
  logic [5:0] v1;
  logic [5:0] v2;
    always @(posedge clk) begin if (e) v0[L] <= d[0] ^ e; end
    always @(posedge clk) begin if (g < 5) v1[6 - 1 - L] <= e; end
    always @(posedge clk) begin if (g < 5) v2[T[g*3 +: 3] +: 2] <= {e, d[0] ^ e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
