module c_zd_ff_1(input clk, input [1:0] s, input [7:0] a, b, output logic [7:0] y, z, output logic [7:0] q);
logic [7:0] c, d; logic [7:0] m;
always_ff @(posedge clk) begin
  y = 0; z = b;
  casez (s) 2'd0, 2'd2: c = a & b; 2'd3: c = a; 2'd1: c = a + b; endcase
  casez (s) 1, 2: begin d[7:3] = 28; d[2:0] = a + b; end 0, 3: begin d[7:5] = b; d[4:0] = 15; end endcase
  y = d == 228 ? y : y ^ a;
  y = y + d;
end
assign q = {d, c};
endmodule
