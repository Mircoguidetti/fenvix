module g241(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd19;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction
  logic [1:0] v0 [8];
  logic [7:0] v1;
  logic [9:2] v2;
  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 9;
    always @(posedge clk) begin v0[g] <= {e, e}; end
    always @(posedge clk) begin v1[0 - g +: 2] <= {e, e}; end
    always @(posedge clk) begin if (e) v2[g * 2] <= d[g]; end
  end endgenerate
  assign o0 = {v0[0],v0[1],v0[2],v0[3],v0[4],v0[5],v0[6],v0[7]};
  assign o1 = v1;
  assign o2 = v2;
endmodule
