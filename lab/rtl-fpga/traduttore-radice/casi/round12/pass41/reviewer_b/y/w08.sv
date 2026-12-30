module w08(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_ff @(posedge clk) begin logic [7:0] u [4]; for (int i=0;i<4;i++) begin u[i][3:0] = a[4*i +: 4]; u[i][7:4] = b[4*i +: 4]; end y <= u[p]; z <= u[q] + u[s]; end
endmodule
