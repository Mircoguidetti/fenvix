module c_fn_ax(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [7:0] P = 8'h31;
  function automatic logic [7:0] h(input int u); if ($clog2(P[9:8]) == 0) return 8'd5; else return 8'd9; endfunction
  localparam logic [7:0] Q = h(1);
  always @(posedge clk) y <= a + Q;
endmodule
