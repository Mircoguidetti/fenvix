module t(input clk, input [31:0] a, input [1:0] i, output logic [31:0] y,e,y1,e1);
typedef struct packed {logic [3:0] h; logic [3:0] l; } s_t; s_t s; s_t [3:0] m; 
always_ff @(posedge clk) begin s<=s_t'(a[7:0]); {s.h,s.l}<={s.l,s.h}+1; if (a[9]) s.h<=4'd2; end assign y=s;
logic [7:0] k; always_ff @(posedge clk) begin k<={k[3:0],k[7:4]}+1; if (a[9]) k[7:4]<=2; end assign e=k;
always_comb begin m='0; foreach(m[j]) begin m[j].h=a[j*4+:4]; m[j].l=j; end y1=m; end
assign e1={a[15:12],4'd3,a[11:8],4'd2,a[7:4],4'd1,a[3:0],4'd0};
endmodule
