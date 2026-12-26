module g101(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd333;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction
  struct packed {logic [2:0] h; logic [7:0] p; logic [1:0] t;} v0;
  logic [1:0] v1 [8];
  logic [7:0] v2;
  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 9;
    always @(posedge clk) begin v0.p[8 - 1 - L] <= d[0] ^ e; end
    always @(posedge clk) begin if (4'd14 < 8) v1[4'd14] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin if (e) v2[7 - g +: 2] <= {e, d[0] ^ e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = {v1[0],v1[1],v1[2],v1[3],v1[4],v1[5],v1[6],v1[7]};
  assign o2 = v2;
endmodule
