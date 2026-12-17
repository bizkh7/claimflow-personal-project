package com.claimflow.mapper;

import com.claimflow.dto.InvestigationReportDTO;
import com.claimflow.dto.ReportPhotoDTO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface InvestigationReportMapper {
    InvestigationReportDTO findByCaseId(Long caseId);
    InvestigationReportDTO findById(Long reportId);
    int insert(InvestigationReportDTO report);
    int update(InvestigationReportDTO report);
    int updateReview(@Param("reportId") Long reportId,
                     @Param("reviewerId") Long reviewerId,
                     @Param("reviewerComment") String reviewerComment);

    List<ReportPhotoDTO> findPhotosByReportId(Long reportId);
    ReportPhotoDTO findPhotoById(Long photoId);
    int insertPhoto(ReportPhotoDTO photo);
    int deletePhoto(Long photoId);
}
