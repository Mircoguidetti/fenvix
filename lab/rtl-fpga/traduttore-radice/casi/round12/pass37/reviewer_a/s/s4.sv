module s4(input wire clk, input wire rst, input wire [15:0] s_axis_tdata, input wire [1:0] s_axis_tkeep, input wire s_axis_tvalid, output wire s_axis_tready, input wire s_axis_tlast, output wire [15:0] m_axis_tdata, output wire [1:0] m_axis_tkeep, output wire m_axis_tvalid, input wire m_axis_tready, output wire m_axis_tlast);
 reg s_axis_tready_reg = 1'b0; reg [15:0] m_axis_tdata_reg={16{1'b0}}; reg [1:0] m_k=0; reg m_v=1'b0,m_vn; reg m_l=0; reg [15:0] t_d=0; reg [1:0] t_k=0; reg t_v=1'b0,t_vn; reg t_l=0; reg s1,s2,s3;
 assign s_axis_tready=s_axis_tready_reg; assign m_axis_tdata=m_axis_tdata_reg; assign m_axis_tkeep=m_k; assign m_axis_tvalid=m_v; assign m_axis_tlast=m_l;
 wire early=m_axis_tready|(~t_v&(~m_v|~s_axis_tvalid));
 always @* begin m_vn=m_v; t_vn=t_v; s1=1'b0; s2=1'b0; s3=1'b0; if (s_axis_tready_reg) begin if (m_axis_tready|~m_v) begin m_vn=s_axis_tvalid; s1=1'b1; end else begin t_vn=s_axis_tvalid; s2=1'b1; end end else if (m_axis_tready) begin m_vn=t_v; t_vn=1'b0; s3=1'b1; end end
 always @(posedge clk) begin s_axis_tready_reg<=early; m_v<=m_vn; t_v<=t_vn; if (s1) begin m_axis_tdata_reg<=s_axis_tdata; m_k<=s_axis_tkeep; m_l<=s_axis_tlast; end else if (s3) begin m_axis_tdata_reg<=t_d; m_k<=t_k; m_l<=t_l; end if (s2) begin t_d<=s_axis_tdata; t_k<=s_axis_tkeep; t_l<=s_axis_tlast; end if (rst) begin s_axis_tready_reg<=1'b0; m_v<=1'b0; t_v<=1'b0; end end
endmodule
