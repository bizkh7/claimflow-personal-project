package com.claimflow.mapper;

import com.claimflow.dto.DashboardSummaryDTO;
import com.claimflow.dto.IncidentCaseDTO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;
import java.util.List;

@Mapper
public interface IncidentCaseMapper {

    DashboardSummaryDTO getDashboardSummary(@Param("investigatorId") Long investigatorId);

    int countCases(@Param("keyword") String keyword,
                   @Param("status") String status,
                   @Param("slaFilter") String slaFilter,
                   @Param("companyId") Long companyId,
                   @Param("investigatorId") Long investigatorId,
                   @Param("incidentType") String incidentType);

    List<IncidentCaseDTO> findCasesPage(@Param("keyword") String keyword,
                                        @Param("status") String status,
                                        @Param("slaFilter") String slaFilter,
                                        @Param("companyId") Long companyId,
                                        @Param("investigatorId") Long investigatorId,
                                        @Param("incidentType") String incidentType,
                                        @Param("offset") int offset,
                                        @Param("pageSize") int pageSize);

    List<IncidentCaseDTO> findUrgentCases(@Param("investigatorId") Long investigatorId,
                                          @Param("limit") int limit);

    IncidentCaseDTO findById(Long caseId);

    String findMaxCaseNumber();

    List<IncidentCaseDTO> findOverlappingSchedules(@Param("investigatorId") Long investigatorId,
                                                   @Param("visitStart") LocalDateTime visitStart,
                                                   @Param("visitEnd") LocalDateTime visitEnd,
                                                   @Param("excludeCaseId") Long excludeCaseId);

    int insert(IncidentCaseDTO incidentCase);

    int update(IncidentCaseDTO incidentCase);

    int updateStatus(@Param("caseId") Long caseId, @Param("status") String status);

    int delete(Long caseId);
}
