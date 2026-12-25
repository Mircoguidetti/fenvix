module t(input clk, input [39:0] d, input [2:0] k, output logic [39:0] q, output logic [7:0] a, output logic [15:0] b, output logic [15:0] c, output logic [39:0] e);
  typedef struct packed { logic [3:0] h; logic [11:0] m; logic [23:0] l; } s_t; s_t s = '0; logic [7:0] ar[5];
  always_ff @(posedge clk) begin {<<8{q}} <= d; {>>{a,b,c}} <= d ^ s; s <= {<<4{d}}; {<<3{e}} <= {d[7:0], s.m, s.l[19:0]}; {>>{ar}} <= {<<{d}}; if (k==ar[k%5][2:0]) s.m[k +: 4] <= d[3:0]; end
endmodule
