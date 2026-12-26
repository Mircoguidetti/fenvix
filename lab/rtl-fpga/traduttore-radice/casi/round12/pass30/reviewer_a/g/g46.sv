module g46(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [14:0] T = 15'd9013;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction
  logic [2:0] v0;
  logic [4:2] v1;
  logic [1:0] v2 [3];
  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 4;
    always @(posedge clk) begin if (2 - g < 3) v0[2 - g] <= e; if (e) v1[$clog2(g + 3)] <= d[g]; if (L + 1 < 3) v2[L + 1] <= {e, d[g]}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = {v2[0],v2[1],v2[2]};
endmodule
