module g(input logic clk, rst_n, en, input logic [31:0][7:0] a, b, input logic [$clog2(32)-1:0] rs, output logic [31:0][23:0] o);
 logic signed [7:0] h [0:31][0:32], v [0:32][0:31]; logic signed [23:0] ac [0:31][0:31];
 logic signed [7:0] r [0:31][0:32], q [0:32][0:31]; for (genvar i=0;i<32;i++) for (genvar j=0;j<32;j++) begin assign h[i][j+1]=r[i][j+1]; assign v[i+1][j]=q[i+1][j]; end
 for (genvar i=0;i<32;i++) begin assign h[i][0]=a[i]; assign v[0][i]=b[i]; for (genvar j=0;j<32;j++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r[i][j+1]<=0; q[i+1][j]<=0; ac[i][j]<=0; end else if (en) begin r[i][j+1]<=h[i][j]; q[i+1][j]<=v[i][j]; ac[i][j]<=ac[i][j]+h[i][j]*v[i][j]; end end
 always_ff @(posedge clk) for (int j=0;j<32;j++) o[j]<=ac[rs][j]; endmodule
