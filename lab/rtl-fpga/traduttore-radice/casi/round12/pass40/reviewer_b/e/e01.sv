package ap; typedef logic [23:0] ad_t; typedef struct packed {ad_t a; logic [2:0] sz; logic [7:0] len; logic [3:0] id;} ar_t; endpackage
module fall #(parameter type T=logic, parameter int unsigned D=2, localparam int unsigned AW=$clog2(D))(input logic clk_i, rst_ni, flush_i, input T data_i, input logic push_i, pop_i, output T data_o, output logic full_o, empty_o, output logic [AW:0] use_o);
 T [D-1:0] mem_d, mem_q; logic [AW-1:0] rp_d,rp_q,wp_d,wp_q; logic [AW:0] c_d,c_q; assign full_o=c_q==(AW+1)'(D); assign empty_o=(c_q==0)&~push_i; assign use_o=c_q;
 always_comb begin rp_d=rp_q; wp_d=wp_q; c_d=c_q; mem_d=mem_q; data_o=mem_q[rp_q]; if (push_i&&~full_o) begin mem_d[wp_q]=data_i; wp_d = wp_q==AW'(D-1)?'0:wp_q+1; c_d=c_q+1; end if (pop_i&&~empty_o) begin rp_d= rp_q==AW'(D-1)?'0:rp_q+1; c_d=c_q-1; end if (push_i&&pop_i&&~full_o&&~empty_o) c_d=c_q; if (c_q==0&&push_i) begin data_o=data_i; if (pop_i) begin c_d=c_q; rp_d=rp_q; wp_d=wp_q; end end end
 always_ff @(posedge clk_i or negedge rst_ni) if(!rst_ni) begin rp_q<='0;wp_q<='0;c_q<='0; mem_q<='{default:'0}; end else if (flush_i) begin rp_q<='0;wp_q<='0;c_q<='0; end else begin rp_q<=rp_d;wp_q<=wp_d;c_q<=c_d;mem_q<=mem_d; end
endmodule
module e01 import ap::*; (input clk, rst_n, fl, input ar_t ar, input arv, output logic arr, output ad_t ba, output logic bv, input br, output logic bl, output logic [3:0] bid);
 ar_t q; logic e,f,pop; fall #(.T(ar_t),.D(3)) u(.clk_i(clk),.rst_ni(rst_n),.flush_i(fl),.data_i(ar),.push_i(arv),.pop_i(pop),.data_o(q),.full_o(f),.empty_o(e),.use_o()); assign arr=~f;
 logic [7:0] bc; ad_t nx; wire [12:0] end4k={1'b0,q.a[11:0]}+((13'(q.len)+13'd1)<<q.sz); assign bl=bc==q.len || (end4k[12] && nx[11:0]==0 && bc!=0); assign bv=~e; assign ba= bc==0? q.a : {q.a[23:12],12'b0}|nx; assign bid=q.id; assign pop=bv&br&bl;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin bc<='0; nx<='0; end else if (fl) begin bc<=0; nx<=0; end else if (bv&&br) begin bc<=bl?'0:bc+1; nx<= bl?'0:(ba[11:0] & ~((24'd1<<q.sz)-24'd1)) + (24'd1<<q.sz); end
endmodule
