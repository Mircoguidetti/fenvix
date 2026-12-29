// banked scratchpad, 16 banks, rotate network 2048 bits; pipelined adder tree of 256 int8xint8
module s4(input logic clk, en, input logic [255:0][7:0] a, w, input logic [3:0] rot, input logic [8:0] ad, input logic we, output logic signed [31:0] acc, output logic [15:0][127:0] q);
 logic signed [15:0] p [256]; logic signed [16:0] l1 [128]; logic signed [17:0] l2 [64]; logic signed [18:0] l3[32]; logic signed [19:0] l4[16]; logic signed [23:0] l5; logic [15:0][127:0] rd;
 always_ff @(posedge clk) if (en) begin for (int i=0;i<256;i++) p[i]<=$signed(a[i])*$signed(w[i]); foreach(l1[i]) l1[i]<=p[2*i]+p[2*i+1]; foreach(l2[i]) l2[i]<=l1[2*i]+l1[2*i+1]; foreach(l3[i]) l3[i]<=l2[2*i]+l2[2*i+1]; foreach(l4[i]) l4[i]<=l3[2*i]+l3[2*i+1]; end
 always_comb begin l5=0; foreach(l4[i]) l5+=l4[i]; end always_ff @(posedge clk) if (en) acc<=acc+l5;
 for (genvar b=0;b<16;b++) begin : bk logic [127:0] m [512]; logic [3:0] sel; assign sel=4'(b)+rot; always_ff @(posedge clk) begin if (we) m[ad]<=a[(16*b)+:16]; rd[b]<=m[ad+9'(b)]; end always_ff @(posedge clk) q[b]<=rd[sel]; end endmodule
