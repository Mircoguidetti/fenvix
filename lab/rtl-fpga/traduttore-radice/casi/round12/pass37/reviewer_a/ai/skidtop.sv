typedef struct packed {logic [7:0] id; logic [2:0][15:0] w; logic last;} pk_t;
module skid #(parameter type T=logic [31:0])(input logic clk,rst, input logic iv, input T id, output logic ir, output logic ov, output T od, input logic orr);
 T b; logic bv; assign ir=!bv; assign ov=iv|bv; assign od=bv?b:id;
 always_ff @(posedge clk) if (rst) bv<=0; else if (iv&&ir&&!orr) begin bv<=1; b<=id; end else if (orr) bv<=0;
endmodule
module skidtop(input logic clk,rst, input logic iv, input pk_t id, output logic ir, output logic ov, output pk_t od, input logic orr, output logic [3:0] cr);
 logic v[3],r[3]; pk_t d[3]; assign v[0]=iv; assign d[0]=id; assign ir=r[0]; for (genvar i=0;i<2;i++) skid #(pk_t) s(.clk,.rst,.iv(v[i]),.id(d[i]),.ir(r[i]),.ov(v[i+1]),.od(d[i+1]),.orr(r[i+1])); assign ov=v[2]; assign od=d[2]; assign r[2]=orr&&cr!=0;
 always_ff @(posedge clk) if (rst) cr<=4'd8; else cr<=cr-4'(ov&&r[2])+4'(iv&&ir);
endmodule
