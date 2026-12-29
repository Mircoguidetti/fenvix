// $past / assertion / function reads of split; struct packed vector of flits, valid bit comb feedback (skid)
module mx7(input clk, input rst, input iv, output ir, input [6:0] d, output ov, input or_, output [6:0] q);
 typedef struct packed {logic v; logic [6:0] d;} f_t; f_t [3:0] s; logic [3:0] rd;
 assign s[0] = '{iv,d};
 assign rd[3] = or_; 
 always_comb for (int i=2;i>=0;i--) rd[i] = rd[i+1] | ~s[i+1].v;
 always_ff @(posedge clk) for (int i=0;i<3;i++) if (rst) s[i+1].v <= 0; else if (rd[i]) s[i+1] <= s[i];
 assign ir=rd[0]; assign ov=s[3].v; assign q=s[3].d;
 wire [6:0] unused = $past(s[1].d);
endmodule
