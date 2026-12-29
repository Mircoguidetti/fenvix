module m1 #(parameter int N=8)(input logic [N-1:0] a, output logic [N-1:0] s);
 for (genvar k = 0; k < N/2; k++) begin : g assign s[2*k+1] = a[k]; assign s[2*k]=~a[k]; end
endmodule
module m2 #(parameter int unsigned N=8)(input logic [N-1:0] a, output logic [N-1:0] s);
 for (genvar k = 0; unsigned'(k) < N; k++) begin : g assign s[N-1-unsigned'(k)] = a[k]; end
endmodule
module m3 #(parameter int unsigned N=8)(input logic [N-1:0] a, output logic [N-1:0] s);
 for (genvar l = 0; l < 3; l++) for (genvar k = 0; k < 2**l; k++) begin : g assign s[(1<<l)-1+k] = a[k]; end
 assign s[7] = a[0];
endmodule
module m4 #(parameter int unsigned N=8)(input logic [N-1:0] a, output logic [N-1:0] s);
 for (genvar l = 0; l < 3; l++) begin : h for (genvar k = 0; k < 2**l; k++) begin : g localparam int unsigned I = 2**l-1+k; assign s[I] = a[k]; end end
 assign s[7] = a[0];
endmodule
module m5(input logic [7:0] a, output logic [7:0] s);
 for (genvar l = 0; l < 3; l++) begin : h for (genvar k = 0; k < 2**l; k++) begin : g assign s[2**l-1+k] = a[k]; end end
 assign s[7] = a[0];
endmodule
module m6(input logic [7:0] a, output logic [7:0] s);
 for (genvar l = 0; l < 3; l++) begin : h for (genvar k = 0; k < 2**l; k++) begin : g assign s[2**l+k] = a[k]; end end
 assign s[0] = a[0];
endmodule
