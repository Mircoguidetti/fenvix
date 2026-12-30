// wide vector unit: N lanes of 32 bits, op by lane, mask, reduction, slides by a variable amount
module g4 #(parameter N=32)(input clk, input [2:0] op, input [N*32-1:0] a, b, input [N-1:0] m, input [$clog2(N)-1:0] sh, output logic [N*32-1:0] y, output logic [31:0] red);
 logic [N*32-1:0] r; logic signed [31:0] x, z;
 always_comb begin r='0; for (int i=0;i<N;i++) begin x=a[i*32+:32]; z=b[i*32+:32]; case (op) 0: r[i*32+:32]=x+z; 1: r[i*32+:32]=x-z; 2: r[i*32+:32]=x<z?x:z; 3: r[i*32+:32]=x>>>z[4:0]; 4: r[i*32+:32]= i+32'(sh)<N ? a[(i+32'(sh))*32+:32] : '0; 5: r[i*32+:32]= i>=32'(sh) ? a[(i-32'(sh))*32+:32] : b[i*32+:32]; default: r[i*32+:32]=x*z; endcase if (!m[i]) r[i*32+:32]=y[i*32+:32]; end end
 always_ff @(posedge clk) y<=r;
 always_comb begin red='0; for (int i=0;i<N;i++) if (m[i]) red += y[i*32+:32]; end
endmodule
