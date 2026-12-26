module g270(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd531;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : B
    localparam L = g * 2 % 5;
  logic [3:0] v0;
  logic [1:0] v1 [4];
  logic [3:0] v2;
    always @(posedge clk) begin if (g < 3) v0[T[g*3 +: 3]] <= e; end
    always @(posedge clk) begin if (g < 3) v1[(g > 1) ? g : g + 3] <= {e, e}; end
    always @(posedge clk) begin if (e) v2[4'd5] <= e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = {v1[0],v1[1],v1[2],v1[3]};
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
