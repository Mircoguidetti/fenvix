module p1(input logic [1:0] m, input logic [7:0] a, output logic [7:0] y); // reads its own other bits
 always_comb begin y[7:4]=a[7:4]; y[3:0]=y[7:4]^a[3:0]; end endmodule
module p2(input logic [7:0] a, output logic [7:0] y); always_comb begin y[3:0]=y[7:4]^a[3:0]; end always_comb y[7:4]=a[7:4]; endmodule
module p3(input logic [7:0] a, output logic [7:0] y); logic [7:0] t; always_comb begin y=t+1; t=a; end endmodule
module p4(input logic [3:0] a, output logic [6:0] t); assign t[6:3]=a; for(genvar i=0;i<3;i++) always_comb t[i]=t[2*i+1]^t[2*i+2]; endmodule
module p5(input logic [3:0][7:0] a, output logic [6:0][7:0] t); assign t[6:3]=a; for(genvar i=0;i<3;i++) always_comb t[i]=t[2*i+1]+t[2*i+2]; endmodule
module p6(input logic [7:0] a, input logic [2:0] i, output logic [7:0] y); always_comb begin y[0]=y[i]; y[7:1]=a[7:1]; end endmodule
module p7(input logic [7:0] a, output logic [3:0] y); logic [3:0] t[0:3]; always_comb begin y=t[1]; t[0]=a[3:0]; end always_comb begin t[1]=t[0]+1; t[2]=0; t[3]=0; end endmodule
module p8(input logic [7:0] a, output logic [7:0] y); function automatic logic f(input logic x); return ~x; endfunction always_comb begin y[0]=f(y[1]); y[1]=a[1]; y[7:2]=0; end endmodule
module p9(input logic [7:0] a, output logic [7:0] y); typedef struct packed {logic [3:0] h,l;} s_t; s_t s; always_comb begin s.l=s.h; s.h=a[7:4]; end assign y=s; endmodule
