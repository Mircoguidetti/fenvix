module reset_partial(input clk, rst_n, input [7:0] d, input [2:0] i, output logic [7:0] q, output logic [7:0] m1);
  logic [7:0] m [0:3];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q[3:0] <= '0; m[0] <= 8'h5; end else begin q <= {q[6:0], d[i]}; m[i[1:0]] <= d; end
  assign m1 = m[1] ^ m[0];
endmodule
