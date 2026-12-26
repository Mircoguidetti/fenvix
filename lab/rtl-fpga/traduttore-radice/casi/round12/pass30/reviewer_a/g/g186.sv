module g186(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [14:0] T = 15'd32343;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  struct packed {logic [2:0] h; logic [4:0] p; logic [1:0] t;} v0;
  logic [4:0][1:0] v1;
  logic [1:0] v2 [5];
  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin v0.p[4'd10] <= d[0] ^ e; if (g < 4) v1[3 - g] <= {e, d[0] ^ e}; if (g < 4) v2[L + 1] <= {e, e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = {v2[0],v2[1],v2[2],v2[3],v2[4]};
endmodule
