// vector register file 32 x 1024 bits in lanes with masks, plus 1024-bit alu
module s3(input logic clk, input logic [4:0] ra, rb, wa, input logic we, input logic [127:0] be, input logic [1:0] op, input logic [1023:0] ext, input logic lx, output logic [1023:0] y);
 logic [1023:0] vrf [32]; logic [1023:0] a,b,r; always_ff @(posedge clk) begin a<=vrf[ra]; b<=vrf[rb]; if (we) for (int i=0;i<128;i++) if (be[i]) vrf[wa][i*8+:8] <= lx ? ext[i*8+:8] : r[i*8+:8]; y<=r; end
 always_comb for (int l=0;l<32;l++) case (op) 0: r[l*32+:32]=a[l*32+:32]+b[l*32+:32]; 1: r[l*32+:32]=a[l*32+:32]*b[l*32+:32]; 2: r[l*32+:32]=$signed(a[l*32+:32])>$signed(b[l*32+:32])?a[l*32+:32]:b[l*32+:32]; default: r[l*32+:32]=a[l*32+:32]>>b[l*32+:5]; endcase endmodule
