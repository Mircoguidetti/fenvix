module g(input logic clk, rst_n, en, input logic [15:0][7:0] a, b, input logic [$clog2(16)-1:0] rs, output logic [15:0][23:0] o);
 logic signed [7:0] h [0:15][0:16], v [0:16][0:15]; logic signed [23:0] ac [0:15][0:15];
 logic signed [7:0] r [0:15][0:16], q [0:16][0:15]; for (genvar i=0;i<16;i++) for (genvar j=0;j<16;j++) begin assign h[i][j+1]=r[i][j+1]; assign v[i+1][j]=q[i+1][j]; end
 for (genvar i=0;i<16;i++) begin assign h[i][0]=a[i]; assign v[0][i]=b[i]; for (genvar j=0;j<16;j++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r[i][j+1]<=0; q[i+1][j]<=0; ac[i][j]<=0; end else if (en) begin r[i][j+1]<=h[i][j]; q[i+1][j]<=v[i][j]; ac[i][j]<=ac[i][j]+h[i][j]*v[i][j]; end end
 always_ff @(posedge clk) for (int j=0;j<16;j++) o[j]<=ac[rs][j]; endmodule
