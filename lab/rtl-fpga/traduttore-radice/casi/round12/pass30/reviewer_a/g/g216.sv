module g216(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd111;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction
  logic [5:2] v0;
  logic [3:0][1:0] v1;
  logic [3:0] v2;
  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 5;
    always @(posedge clk) begin if (g < 3) v0[g << 1] <= d[0] ^ e; end
    always @(posedge clk) begin if (e) v1[1 - g] <= {e, d[g]}; end
    always @(posedge clk) begin if (e) v2[$clog2(g + 3)] <= e; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
