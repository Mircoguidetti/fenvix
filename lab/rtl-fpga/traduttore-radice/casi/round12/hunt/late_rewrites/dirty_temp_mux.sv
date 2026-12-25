module dirty_temp_mux(input clk, input [6:0] a, b, input c, output logic [3:0] q);
  always_ff @(posedge clk) begin automatic logic [6:0] t; if (c) t = a - b; else t = -b;
    q[0] <= t[6] & t[5]; q[1] <= t == 7'h7f; q[2] <= &t[6:3]; q[3] <= |(t & 7'h70); end
endmodule
