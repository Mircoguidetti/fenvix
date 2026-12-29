module p7(input clk, input [7:0] a, output logic [7:0] sb);
 function automatic logic [7:0] gm(logic [7:0] x,y); gm=0; for (int i=0;i<8;i++) begin if (y[i]) gm^=x; x={x[6:0],1'b0}^(x[7]?8'h1b:8'h0); end endfunction function automatic logic [7:0] inv(logic [7:0] x); logic [7:0] x2,x4,x8,x16,x32,x64,x128; x2=gm(x,x);x4=gm(x2,x2);x8=gm(x4,x4);x16=gm(x8,x8);x32=gm(x16,x16);x64=gm(x32,x32);x128=gm(x64,x64); inv=gm(gm(gm(gm(gm(gm(x2,x4),x8),x16),x32),x64),x128); endfunction
 logic [7:0] sx [256]; for (genvar g=0;g<256;g++) assign sx[g]=inv(8'(g))^8'h63; always_ff @(posedge clk) sb<=sx[a]; endmodule
