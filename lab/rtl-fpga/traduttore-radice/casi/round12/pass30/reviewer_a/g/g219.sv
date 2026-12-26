module g219(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd7;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  logic [1:0] v0 [5];
  logic [4:0] v1;
  logic [4:0][1:0] v2;
  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin v0[g * 2] <= {e, e}; end
    always @(posedge clk) begin if (T[g*3 +: 3] < 5) v1[T[g*3 +: 3]] <= e; end
    always @(posedge clk) begin if (g << 1 < 5) v2[g << 1] <= {e, d[0] ^ e}; end
  end endgenerate
  assign o0 = {v0[0],v0[1],v0[2],v0[3],v0[4]};
  assign o1 = v1;
  assign o2 = v2;
endmodule
