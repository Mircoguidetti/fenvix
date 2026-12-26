module g37(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd23;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction
  struct packed {logic [2:0] h; logic [7:0] p; logic [1:0] t;} v0;
  logic [9:2] v1;
  logic [1:0] v2 [8];
  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 9;
    always @(posedge clk) begin if (e) v0.p[g ^ 7] <= e; if (4'd2 < 8) v1[4'd2] <= d[0] ^ e; v2[7 - g] <= {e, e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = {v2[0],v2[1],v2[2],v2[3],v2[4],v2[5],v2[6],v2[7]};
endmodule
