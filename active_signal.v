`timescale 1ns / 1ps
module active_signal#(
    parameter LANE = 4 ,
    parameter BIT  = 16
)(
    input                     sys_clk                     ,
    input                     rst_n                       ,
    input                     dds_resync                  ,
    input                     dds_pola                    ,
    input           [31:0]    dds_phase_step              ,

    output     reg  [BIT-1:0] dds_signal_i0               ,
    output     reg  [BIT-1:0] dds_signal_i1               ,
    output     reg  [BIT-1:0] dds_signal_i2               ,
    output     reg  [BIT-1:0] dds_signal_i3               ,

    output     reg  [BIT-1:0] dds_signal_q0               ,
    output     reg  [BIT-1:0] dds_signal_q1               ,
    output     reg  [BIT-1:0] dds_signal_q2               ,
    output     reg  [BIT-1:0] dds_signal_q3               ,
    
    output     reg            dds_signal_tvalid=0            
);

reg     [31 : 0]              f_word                      ;
reg     [31 : 0]              p_word          [LANE-1:0]  ;
 
wire    [BIT*2-1 : 0]         sin_cos         [LANE-1:0]  ;
wire                          dds_data_tvalid [LANE-1:0]  ;
reg     [71 : 0]              control_word    [LANE-1:0]  ; 

reg     [BIT-1 : 0]           sin_reg         [LANE-1:0]  ;
reg     [BIT-1 : 0]           cos_reg         [LANE-1:0]  ;

(* equivalent_reg_removal = "no" , KEEP = "TRUE"  *)
reg	    rst_r1 = 1;
(* max_fanout=50 *)
reg     [LANE-1 : 0]          rst_r2={LANE{1'b1}};
reg     [LANE-1 : 0]          rst_r3={LANE{1'b1}};
reg     [LANE-1 : 0]          rst_r4={LANE{1'b1}};

always @ (posedge sys_clk)
    rst_r1 <= ~rst_n;
always @ (posedge sys_clk)
    rst_r2 <= {LANE{rst_r1}};
always @ (posedge sys_clk)
    rst_r3 <= rst_r2;
always @ (posedge sys_clk)
    rst_r4 <= rst_r3;

integer j; 
always @ (posedge sys_clk)begin
    if(rst_r1)begin
        f_word <= 32'd0;
        for(j=0; j<LANE; j=j+1)begin
            p_word[j] <= 32'd0;
        end
    end
    else begin
        p_word[0 ] <= 32'd0 ;
        for(j=1; j<LANE; j=j+1)begin
            p_word[j] <= j*dds_phase_step;
        end
        f_word <= LANE*dds_phase_step;
    end
end

genvar i; 
generate
    for(i=0;i<LANE;i=i+1)
    begin: dds_signal
        always @(posedge sys_clk )
            control_word[i] <= {7'd0,dds_resync,p_word[i],f_word};
            dds u_dds (
                .aclk                   (sys_clk            ),// input wire aclk
                .aresetn                (~rst_r4[i]         ),// input wire aresetn
                .s_axis_phase_tvalid    (1'b1               ),// input wire s_axis_phase_tvalid
                .s_axis_phase_tdata     (control_word[i]    ),// input wire [71 : 0] s_axis_phase_tdata
                .m_axis_data_tvalid     (dds_data_tvalid[i] ),// output wire m_axis_data_tvalid
                .m_axis_data_tdata      (sin_cos[i]         ) // output wire [15 : 0] m_axis_data_tdata
            );
        always @(posedge sys_clk )
            cos_reg[i] <= sin_cos[i][15: 0];
        always @(posedge sys_clk )
            sin_reg[i] <= sin_cos[i][31:16];
    end
endgenerate

always @(posedge sys_clk )
    dds_signal_tvalid <= dds_data_tvalid[0] && dds_data_tvalid[1] && dds_data_tvalid[2] && dds_data_tvalid[3];

always @ (posedge sys_clk)begin
    if(dds_pola==0)begin
        dds_signal_i0  <= cos_reg[0];
        dds_signal_i1  <= cos_reg[1];
        dds_signal_i2  <= cos_reg[2];
        dds_signal_i3  <= cos_reg[3];

        dds_signal_q0  <= sin_reg[0];
        dds_signal_q1  <= sin_reg[1];
        dds_signal_q2  <= sin_reg[2];
        dds_signal_q3  <= sin_reg[3];
    end
    else begin
        dds_signal_i0  <= sin_reg[0];
        dds_signal_i1  <= sin_reg[1];
        dds_signal_i2  <= sin_reg[2];
        dds_signal_i3  <= sin_reg[3];

        dds_signal_q0  <= cos_reg[0];
        dds_signal_q1  <= cos_reg[1];
        dds_signal_q2  <= cos_reg[2];
        dds_signal_q3  <= cos_reg[3];
    end
end

endmodule
