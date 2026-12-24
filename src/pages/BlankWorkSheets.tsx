
import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useApp } from '@/context/AppContext';
import { useWorkLogs } from '@/context/WorkLogsContext/WorkLogsContext';
import { WorkLog } from '@/types/models';
import BlankWorkSheetHeader from '@/components/worksheets/page/BlankWorkSheetHeader';
import BlankWorkSheetForm from '@/components/worksheets/BlankWorkSheetForm';
import BlankWorkSheetList from '@/components/worksheets/BlankWorkSheetList';
import BlankWorkSheetTabContent from '@/components/worksheets/page/BlankWorkSheetTabContent';
import { AlertDialog, AlertDialogTrigger } from '@/components/ui/alert-dialog';
import BlankSheetPDFOptionsDialog from '@/components/worksheets/BlankSheetPDFOptionsDialog';
import { generatePDF } from '@/utils/pdf';
import { isBlankWorksheet } from '@/components/worksheets/form/utils/generateUniqueIds';
import PermissionGate from '@/components/common/PermissionGate';
import { usePermissions } from '@/context/PermissionsContext';

const BlankWorkSheets: React.FC = () => {
  const navigate = useNavigate();
  const { hasPermission } = usePermissions();
  const { projectInfos = [] } = useApp();
  const { workLogs = [] } = useWorkLogs();
  const [activeTab, setActiveTab] = useState<string>("list");
  const [editingWorkLogId, setEditingWorkLogId] = useState<string | null>(null);
  const [pdfOptionsOpen, setPdfOptionsOpen] = useState<boolean>(false);
  const [selectedWorkLogId, setSelectedWorkLogId] = useState<string | null>(null);
  const [isExporting, setIsExporting] = useState<boolean>(false);
  
  // Filter only blank worksheets using the isBlankWorksheet property
  const blankWorksheets = workLogs.filter(log => log.isBlankWorksheet === true);
  
  const handleCreateNew = () => {
    if (!hasPermission('blanklogs.create')) return;
    setEditingWorkLogId(null);
    setActiveTab("new");
  };
  
  const handleEdit = (workLogId: string) => {
    if (!hasPermission('blanklogs.edit')) return;
    setEditingWorkLogId(workLogId);
    setActiveTab("new");
  };

  const handleFormSuccess = () => {
    setEditingWorkLogId(null);
    setActiveTab("list");
  };
  
  const getWorkLogById = (id: string) => {
    const workLog = workLogs.find(log => log.id === id);
    if (!workLog) {
      throw new Error(`WorkLog with ID ${id} not found`);
    }
    return workLog;
  };
  
  // Function to handle PDF export
  const handleExportPDF = async (id: string) => {
    try {
      setSelectedWorkLogId(id);
      setPdfOptionsOpen(true);
    } catch (error) {
      console.error('Error preparing PDF export:', error);
    }
  };
  
  // Function to handle Print
  const handlePrint = async (id: string) => {
    try {
      const workLog = getWorkLogById(id);
      
      setIsExporting(true);
      await generatePDF({
        workLog,
        action: 'print',
        config: {
          includeCompanyHeader: true,
          includeClientInfo: true,
          includeSignature: true
        }
      });
      setIsExporting(false);
    } catch (error) {
      console.error('Error printing worksheet:', error);
      setIsExporting(false);
    }
  };
  
  // Function to generate PDF with selected options
  const generateWorkSheetPDF = async (options: any) => {
    if (!selectedWorkLogId) return;
    
    try {
      const workLog = getWorkLogById(selectedWorkLogId);
      
      setIsExporting(true);
      await generatePDF({
        workLog,
        action: 'download',
        config: options
      });
      
      setPdfOptionsOpen(false);
      setIsExporting(false);
      setSelectedWorkLogId(null);
    } catch (error) {
      console.error('Error generating PDF:', error);
      setIsExporting(false);
    }
  };
  
  // Get the initial data for editing
  const initialData = editingWorkLogId ? getWorkLogById(editingWorkLogId) : undefined;
  
  return (
    <div className="animate-fade-in space-y-6">
      <BlankWorkSheetHeader onCreateNew={handleCreateNew} />
      
      <Tabs value={activeTab} onValueChange={setActiveTab}>
        <TabsList className="grid grid-cols-2 max-w-md mb-8">
          <TabsTrigger value="list">Liste des fiches</TabsTrigger>
          <PermissionGate permission="blanklogs.create"><TabsTrigger value="new">Nouvelle fiche</TabsTrigger></PermissionGate>
        </TabsList>
        
        <BlankWorkSheetTabContent value="list">
          <BlankWorkSheetList 
            sheets={blankWorksheets}
            onCreateNew={handleCreateNew}
            onEdit={handleEdit}
            onExportPDF={handleExportPDF}
            onPrint={handlePrint}
          />
        </BlankWorkSheetTabContent>
        
        <PermissionGate permission={editingWorkLogId ? 'blanklogs.edit' : 'blanklogs.create'}><BlankWorkSheetTabContent value="new">
          <BlankWorkSheetForm
            initialData={initialData}
            editingWorkLogId={editingWorkLogId}
            onSuccess={handleFormSuccess}
            isBlankWorksheet={true}
            projectInfos={projectInfos}
            existingWorkLogs={workLogs}
          />
        </BlankWorkSheetTabContent></PermissionGate>
      </Tabs>
      
      <AlertDialog open={pdfOptionsOpen} onOpenChange={setPdfOptionsOpen}>
        <AlertDialogTrigger className="hidden" />
        <BlankSheetPDFOptionsDialog
          onOpenChange={setPdfOptionsOpen}
          onExport={generateWorkSheetPDF}
          isLoading={isExporting}
        />
      </AlertDialog>
    </div>
  );
};

export default BlankWorkSheets;
